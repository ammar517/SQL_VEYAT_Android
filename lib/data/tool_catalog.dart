// Araç Tanımları — Termux üzerinden gerçekten çalışan komutlar
//
// Her araç: ad, açıklama, ikon, kategori, hedef tipi ve komut şablonu.
// Şablon {hedef} yer tutucusunu alır; hedefsiz araçlar doğrudan çalışır.
import 'package:flutter/material.dart';
import '../theme.dart';

enum ToolInput { none, host, url, file }

class ToolDef {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final Color color;
  final ToolInput input;
  final String hint;
  final String Function(String target) build;

  const ToolDef({
    required this.id,
    required this.name,
    required this.desc,
    required this.icon,
    required this.color,
    required this.input,
    required this.hint,
    required this.build,
  });
}

class ToolCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<ToolDef> tools;

  const ToolCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.tools,
  });
}

const _net = SQLVeyatTheme.accent;
const _web = SQLVeyatTheme.success;
const _osint = SQLVeyatTheme.warning;
const _file = SQLVeyatTheme.error;
const _sys = SQLVeyatTheme.violet;

final List<ToolCategory> toolCatalog = [
  ToolCategory(
    title: 'AĞ',
    icon: Icons.wifi_rounded,
    color: _net,
    tools: [
      ToolDef(
        id: 'ping',
        name: 'Ping',
        desc: '4 paket ile erişilebilirlik testi',
        icon: Icons.network_ping_rounded,
        color: _net,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'ping -c 4 -W 3 "$t"',
      ),
      ToolDef(
        id: 'traceroute',
        name: 'Traceroute',
        desc: 'Hedefe giden yol atlamaları',
        icon: Icons.route_rounded,
        color: _net,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'traceroute -m 20 -w 2 "$t" 2>&1 || traceroute -n -m 20 "$t"',
      ),
      ToolDef(
        id: 'dns',
        name: 'DNS Sorgusu',
        desc: 'A, MX, TXT, NS kayıtları',
        icon: Icons.dns_rounded,
        color: _net,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'echo "--- A ---"; dig +short A "$t"; '
            'echo "--- MX ---"; dig +short MX "$t"; '
            'echo "--- TXT ---"; dig +short TXT "$t"; '
            'echo "--- NS ---"; dig +short NS "$t"',
      ),
      ToolDef(
        id: 'reverse',
        name: 'Reverse DNS',
        desc: 'IP adresinden PTR kaydı',
        icon: Icons.swap_horiz_rounded,
        color: _net,
        input: ToolInput.host,
        hint: '8.8.8.8',
        build: (t) => 'dig +short -x "$t"',
      ),
      ToolDef(
        id: 'port',
        name: 'Port Taraması',
        desc: 'Yaygın 21 port hızlı kontrol',
        icon: Icons.settings_ethernet_rounded,
        color: _net,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'for p in 21 22 23 25 53 80 110 143 443 445 587 993 '
            '995 1433 1521 3306 3389 5432 6379 8080 8443; do '
            '(echo >/dev/tcp/"${t}"/${p}) >/dev/null 2>&1 && echo "acik: ${p}"; '
            'done; echo "tarama bitti"',
      ),
      ToolDef(
        id: 'whois',
        name: 'WHOIS',
        desc: 'Alan adı kayıt bilgileri',
        icon: Icons.badge_rounded,
        color: _net,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'whois "$t" 2>&1 | head -60',
      ),
    ],
  ),
  ToolCategory(
    title: 'WEB',
    icon: Icons.language_rounded,
    color: _web,
    tools: [
      ToolDef(
        id: 'headers',
        name: 'HTTP Başlıkları',
        desc: 'Yanıt başlıkları ve durum kodu',
        icon: Icons.receipt_long_rounded,
        color: _web,
        input: ToolInput.url,
        hint: 'https://example.com',
        build: (t) => 'curl -sS -D - -o /dev/null --max-time 15 "$t"',
      ),
      ToolDef(
        id: 'tls',
        name: 'TLS Sertifikası',
        desc: 'Sertifika zinciri ve süresi',
        icon: Icons.verified_user_rounded,
        color: _web,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'echo | openssl s_client -connect "$t":443 '
            '-servername "$t" 2>/dev/null '
            '| openssl x509 -noout -subject -issuer -dates -fingerprint',
      ),
      ToolDef(
        id: 'redirect',
        name: 'Yönlendirme Zinciri',
        desc: 'Her adımı ayrı gösterir',
        icon: Icons.alt_route_rounded,
        color: _web,
        input: ToolInput.url,
        hint: 'https://example.com',
        build: (t) => 'curl -sS -L -o /dev/null -w '
            '"adim %{num_redirects} -> %{url_effective} (%{http_code})\\n" '
            '--max-time 20 "$t"',
      ),
      ToolDef(
        id: 'robots',
        name: 'robots.txt',
        desc: 'Kısıtlanmış yollar',
        icon: Icons.smart_toy_rounded,
        color: _web,
        input: ToolInput.url,
        hint: 'https://example.com',
        build: (t) => 'curl -sS --max-time 15 "${t%/}/robots.txt" | head -60',
      ),
      ToolDef(
        id: 'tech',
        name: 'Teknoloji İzleri',
        desc: 'Sunucu / çatı tespiti',
        icon: Icons.memory_rounded,
        color: _web,
        input: ToolInput.url,
        hint: 'https://example.com',
        build: (t) => 'curl -sS -D - -o /dev/null --max-time 15 "$t" '
            '| grep -iE "server|x-powered-by|via|x-generator|set-cookie"',
      ),
    ],
  ),
  ToolCategory(
    title: 'OSINT',
    icon: Icons.search_rounded,
    color: _osint,
    tools: [
      ToolDef(
        id: 'ip',
        name: 'IP Bilgisi',
        desc: 'Genel IP ve coğrafi bilgi',
        icon: Icons.public_rounded,
        color: _osint,
        input: ToolInput.none,
        hint: '',
        build: (_) => 'curl -sS --max-time 15 https://ipinfo.io/json',
      ),
      ToolDef(
        id: 'asn',
        name: 'ASN Sorgusu',
        desc: 'Hedefin ağ sahibi',
        icon: Icons.hub_rounded,
        color: _osint,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) =>
            'curl -sS --max-time 15 "https://api.hackertarget.com/aslookup/?q=$t"',
      ),
      ToolDef(
        id: 'subdomain',
        name: 'Alt Alan Adı',
        desc: 'Pasif alt alan adı keşfi',
        icon: Icons.account_tree_rounded,
        color: _osint,
        input: ToolInput.host,
        hint: 'example.com',
        build: (t) => 'curl -sS --max-time 25 '
            '"https://crt.sh/?q=%25.$t&output=json" | tr "," "\\n" '
            '| grep -oE "[a-zA-Z0-9._-]+\\.$t" | sort -u | head -40',
      ),
      ToolDef(
        id: 'headersec',
        name: 'Güvenlik Başlıkları',
        desc: 'Eksik güvenlik başlıkları',
        icon: Icons.shield_rounded,
        color: _osint,
        input: ToolInput.url,
        hint: 'https://example.com',
        build: (t) => 'curl -sS -D - -o /dev/null --max-time 15 "$t" '
            '| grep -iE "strict-transport|content-security|x-frame|'
            'x-content-type|referrer-policy|permissions-policy" '
            '|| echo "guvenlik basligi yok"',
      ),
    ],
  ),
  ToolCategory(
    title: 'DOSYA',
    icon: Icons.insert_drive_file_rounded,
    color: _file,
    tools: [
      ToolDef(
        id: 'hash',
        name: 'Hash Hesapla',
        desc: 'SHA-256 + MD5 özeti',
        icon: Icons.fingerprint_rounded,
        color: _file,
        input: ToolInput.file,
        hint: '/sdcard/Download/dosya',
        build: (t) => 'echo "SHA-256:"; sha256sum "$t"; echo "MD5:"; md5sum "$t"',
      ),
      ToolDef(
        id: 'fileinfo',
        name: 'Dosya Bilgisi',
        desc: 'Tür, boyut, izinler',
        icon: Icons.info_rounded,
        color: _file,
        input: ToolInput.file,
        hint: '/sdcard/Download/dosya',
        build: (t) => 'file "$t"; stat "$t"',
      ),
      ToolDef(
        id: 'strings',
        name: 'Metin Ayıklama',
        desc: 'Binary içinden okunabilir metin',
        icon: Icons.text_snippet_rounded,
        color: _file,
        input: ToolInput.file,
        hint: '/sdcard/Download/dosya',
        build: (t) => 'strings "$t" | head -80',
      ),
    ],
  ),
  ToolCategory(
    title: 'SİSTEM',
    icon: Icons.memory_rounded,
    color: _sys,
    tools: [
      ToolDef(
        id: 'sysinfo',
        name: 'Sistem Bilgisi',
        desc: 'Çekirdek, mimari, süre',
        icon: Icons.phone_android_rounded,
        color: _sys,
        input: ToolInput.none,
        hint: '',
        build: (_) => 'uname -a; echo; uptime; echo; getprop ro.product.model',
      ),
      ToolDef(
        id: 'storage',
        name: 'Depolama',
        desc: 'Disk kullanımı',
        icon: Icons.sd_storage_rounded,
        color: _sys,
        input: ToolInput.none,
        hint: '',
        build: (_) => 'df -h 2>/dev/null | head -15',
      ),
      ToolDef(
        id: 'procs',
        name: 'Süreçler',
        desc: 'En çok CPU kullanan 15 süreç',
        icon: Icons.speed_rounded,
        color: _sys,
        input: ToolInput.none,
        hint: '',
        build: (_) =>
            'ps -A -o pid,pcpu,pmem,comm 2>/dev/null | sort -k2 -rn | head -15',
      ),
      ToolDef(
        id: 'netstat',
        name: 'Açık Bağlantılar',
        desc: 'Dinlenen portlar',
        icon: Icons.lan_rounded,
        color: _sys,
        input: ToolInput.none,
        hint: '',
        build: (_) => 'netstat -tuln 2>/dev/null | head -30',
      ),
    ],
  ),
];
