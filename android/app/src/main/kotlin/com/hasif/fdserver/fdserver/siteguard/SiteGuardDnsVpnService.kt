package com.hasif.fdserver.fdserver.siteguard

import android.app.PendingIntent
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import androidx.core.app.NotificationCompat
import com.hasif.fdserver.fdserver.MainActivity
import com.hasif.fdserver.fdserver.R
import com.hasif.fdserver.fdserver.focus_guard.FocusSensorMonitor
import java.io.FileInputStream
import java.io.FileOutputStream
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Optional second-layer local DNS-filtering VpnService (OFF by default).
 *
 * Routes ONLY DNS queries (via virtual DNS server 10.88.0.1/32) through the local TUN interface
 * so regular TCP/UDP traffic bypasses the VPN at full speed.
 *
 * - Queries matching [SiteGuardPrefs.getBlocklist] receive an immediate NXDOMAIN response.
 * - Allowed queries are forwarded to upstream DNS (1.1.1.1, fallback 8.8.8.8) using a
 *   [protect]ed DatagramSocket.
 * - Works even if OperaGuardService (Accessibility) is disabled.
 */
class SiteGuardDnsVpnService : VpnService() {

    private var tunInterface: ParcelFileDescriptor? = null
    private var workerThread: Thread? = null
    private val running = AtomicBoolean(false)

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopVpn()
                return START_NOT_STICKY
            }
            ACTION_START, null -> {
                startVpn()
                return START_STICKY
            }
        }
        return START_NOT_STICKY
    }

    override fun onRevoke() {
        stopVpn()
        super.onRevoke()
    }

    override fun onDestroy() {
        stopVpn()
        super.onDestroy()
    }

    private fun startVpn() {
        if (running.getAndSet(true)) return
        isRunning.set(true)
        SiteGuardPrefs.setDnsVpnEnabled(this, true)

        SiteGuardNotificationHelper.ensureChannels(this)
        val openAppIntent = PendingIntent.getActivity(
            this,
            SiteGuardNotificationHelper.DNS_VPN_NOTIFICATION_ID,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notification = NotificationCompat.Builder(this, SiteGuardNotificationHelper.VPN_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("SiteGuard DNS Shield Active")
            .setContentText("Filtering blocked domains locally via on-device DNS")
            .setOngoing(true)
            .setContentIntent(openAppIntent)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                SiteGuardNotificationHelper.DNS_VPN_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(SiteGuardNotificationHelper.DNS_VPN_NOTIFICATION_ID, notification)
        }

        try {
            val builder = Builder()
                .setSession("SiteGuard Local DNS")
                .setMtu(1500)
                .addAddress(VPN_CLIENT_IP, 32)
                .addDnsServer(VPN_DNS_IP)
                .addRoute(VPN_DNS_IP, 32)
                .setBlocking(true)

            try {
                builder.addDisallowedApplication(packageName)
            } catch (_: Exception) {
            }

            tunInterface = builder.establish()
            if (tunInterface == null) {
                stopVpn()
                return
            }

            workerThread = Thread({ runDnsLoop() }, "SiteGuardDnsVpn").apply { start() }
        } catch (_: Throwable) {
            stopVpn()
        }
    }

    private fun stopVpn() {
        running.set(false)
        isRunning.set(false)
        SiteGuardPrefs.setDnsVpnEnabled(this, false)

        try {
            tunInterface?.close()
        } catch (_: Throwable) {
        }
        tunInterface = null

        try {
            workerThread?.interrupt()
        } catch (_: Throwable) {
        }
        workerThread = null

        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Throwable) {
        }
        stopSelf()
    }

    private fun runDnsLoop() {
        val fd = tunInterface?.fileDescriptor ?: return
        val input = FileInputStream(fd)
        val output = FileOutputStream(fd)
        val packetBuffer = ByteArray(4096)

        while (running.get()) {
            val length = try {
                input.read(packetBuffer)
            } catch (_: Throwable) {
                break
            }
            if (length <= 0) continue

            val response = handleIpPacket(packetBuffer, length)
            if (response != null) {
                try {
                    output.write(response)
                } catch (_: Throwable) {
                    break
                }
            }
        }
    }

    private fun handleIpPacket(packet: ByteArray, length: Int): ByteArray? {
        if (length < 28) return null
        val version = (packet[0].toInt() shr 4) and 0x0F
        if (version != 4) return null

        val ihl = (packet[0].toInt() and 0x0F) * 4
        if (ihl < 20 || length < ihl + 8) return null

        val protocol = packet[9].toInt() and 0xFF
        if (protocol != 17) return null // UDP only

        val srcPort = ((packet[ihl].toInt() and 0xFF) shl 8) or (packet[ihl + 1].toInt() and 0xFF)
        val dstPort = ((packet[ihl + 2].toInt() and 0xFF) shl 8) or (packet[ihl + 3].toInt() and 0xFF)
        if (dstPort != 53) return null // DNS only

        val dnsOffset = ihl + 8
        val dnsLength = length - dnsOffset
        if (dnsLength < 12) return null

        val dnsQuery = packet.copyOfRange(dnsOffset, length)
        val qname = parseDnsQname(dnsQuery)

        val blocklist = SiteGuardPrefs.getBlocklist(this)
        val isBypassActive = FocusSensorMonitor.getInstance(this).isEmergencyBypassActive()
        val matchedDomain = if (!isBypassActive && qname != null) {
            DomainMatcher.findBlockedMatch(qname, blocklist)
        } else {
            null
        }

        val dnsResponse: ByteArray = if (matchedDomain != null) {
            SiteGuardPrefs.incrementBlocksToday(this)
            OperaGuardService.emitBlockedEvent(matchedDomain, System.currentTimeMillis())
            buildNxDomainResponse(dnsQuery)
        } else {
            forwardDnsQuery(dnsQuery) ?: return null
        }

        val srcIp = packet.copyOfRange(12, 16)
        val dstIp = packet.copyOfRange(16, 20)
        return buildIpv4UdpPacket(
            srcIp = dstIp,
            dstIp = srcIp,
            srcPort = dstPort,
            dstPort = srcPort,
            payload = dnsResponse
        )
    }

    /**
     * Parses the first QNAME from a standard DNS query payload (starts at byte 12).
     */
    private fun parseDnsQname(dns: ByteArray): String? {
        var idx = 12
        val labels = mutableListOf<String>()
        while (idx < dns.size) {
            val len = dns[idx].toInt() and 0xFF
            if (len == 0) break
            if ((len and 0xC0) != 0) break // Pointer compression not expected in query QNAME
            idx++
            if (idx + len > dns.size) return null
            labels.add(String(dns, idx, len, Charsets.US_ASCII))
            idx += len
        }
        return if (labels.isEmpty()) null else labels.joinToString(".")
    }

    /**
     * Crafts a minimal valid DNS NXDOMAIN (RCODE = 3) response copying the query header & question.
     */
    private fun buildNxDomainResponse(query: ByteArray): ByteArray {
        val resp = query.copyOf()
        // Flags byte 2: QR=1 (response), preserve OPCODE & RD
        resp[2] = ((query[2].toInt() and 0x79) or 0x80).toByte()
        // Flags byte 3: RA=1, RCODE=3 (NXDOMAIN)
        resp[3] = 0x83.toByte()
        // Zero ANCOUNT, NSCOUNT, ARCOUNT (bytes 6..11)
        for (i in 6 until 12) {
            resp[i] = 0
        }
        return resp
    }

    private fun forwardDnsQuery(query: ByteArray): ByteArray? {
        for (upstream in UPSTREAM_DNS_SERVERS) {
            var socket: DatagramSocket? = null
            try {
                socket = DatagramSocket()
                protect(socket)
                socket.soTimeout = 2500
                val address = InetAddress.getByName(upstream)
                socket.send(DatagramPacket(query, query.size, address, 53))
                val respBuf = ByteArray(2048)
                val respPacket = DatagramPacket(respBuf, respBuf.size)
                socket.receive(respPacket)
                return respBuf.copyOfRange(0, respPacket.length)
            } catch (_: Throwable) {
            } finally {
                try {
                    socket?.close()
                } catch (_: Throwable) {
                }
            }
        }
        return null
    }

    private fun buildIpv4UdpPacket(
        srcIp: ByteArray,
        dstIp: ByteArray,
        srcPort: Int,
        dstPort: Int,
        payload: ByteArray
    ): ByteArray {
        val ipHeaderLen = 20
        val udpLen = 8 + payload.size
        val totalLen = ipHeaderLen + udpLen
        val out = ByteArray(totalLen)

        // IPv4 Header
        out[0] = 0x45.toByte() // Version 4, IHL 5
        out[1] = 0
        out[2] = ((totalLen shr 8) and 0xFF).toByte()
        out[3] = (totalLen and 0xFF).toByte()
        out[4] = 0
        out[5] = 0
        out[6] = 0x40.toByte() // Don't Fragment
        out[7] = 0
        out[8] = 64.toByte()   // TTL
        out[9] = 17.toByte()   // UDP
        out[10] = 0
        out[11] = 0
        System.arraycopy(srcIp, 0, out, 12, 4)
        System.arraycopy(dstIp, 0, out, 16, 4)

        val ipChecksum = computeChecksum(out, 0, ipHeaderLen)
        out[10] = ((ipChecksum shr 8) and 0xFF).toByte()
        out[11] = (ipChecksum and 0xFF).toByte()

        // UDP Header (checksum 0 is valid for IPv4 UDP)
        out[20] = ((srcPort shr 8) and 0xFF).toByte()
        out[21] = (srcPort and 0xFF).toByte()
        out[22] = ((dstPort shr 8) and 0xFF).toByte()
        out[23] = (dstPort and 0xFF).toByte()
        out[24] = ((udpLen shr 8) and 0xFF).toByte()
        out[25] = (udpLen and 0xFF).toByte()
        out[26] = 0
        out[27] = 0

        System.arraycopy(payload, 0, out, 28, payload.size)
        return out
    }

    private fun computeChecksum(data: ByteArray, offset: Int, length: Int): Int {
        var sum = 0L
        var i = offset
        while (i < offset + length - 1) {
            val word = ((data[i].toInt() and 0xFF) shl 8) or (data[i + 1].toInt() and 0xFF)
            sum += word
            i += 2
        }
        if (length % 2 != 0) {
            sum += (data[offset + length - 1].toInt() and 0xFF) shl 8
        }
        while ((sum shr 16) != 0L) {
            sum = (sum and 0xFFFF) + (sum shr 16)
        }
        return (sum.inv() and 0xFFFF).toInt()
    }

    companion object {
        const val ACTION_START = "com.hasif.fdserver.SITEGUARD_VPN_START"
        const val ACTION_STOP = "com.hasif.fdserver.SITEGUARD_VPN_STOP"

        private const val VPN_CLIENT_IP = "10.88.0.2"
        private const val VPN_DNS_IP = "10.88.0.1"
        private val UPSTREAM_DNS_SERVERS = listOf("1.1.1.1", "8.8.8.8")

        val isRunning = AtomicBoolean(false)
    }
}
