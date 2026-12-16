import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const novaBlue = Color(0xFF268BFF);
const panel = Color(0xFF171C26);
const panel2 = Color(0xFF202837);
const bg = Color(0xFF090D14);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const NovaApp());
}

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'STREAMING LIVE STUDIO BY NOVA',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: novaBlue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const PlatformPage(),
      );
}

class PlatformPage extends StatelessWidget {
  const PlatformPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('NOVA', style: TextStyle(
                      fontSize: 42, fontWeight: FontWeight.w900,
                      letterSpacing: 8, color: novaBlue)),
                    const Text('STREAMING LIVE STUDIO',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    const Text('BY NOVA', style: TextStyle(
                      color: Colors.white54, letterSpacing: 4)),
                    const SizedBox(height: 28),
                    const Text('PILIH PLATFORM LIVE',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(child: PlatformCard(
                          title: 'TikTok LIVE', icon: Icons.music_note,
                          onTap: () => openConnection(context, 'TikTok LIVE'))),
                        const SizedBox(width: 14),
                        Expanded(child: PlatformCard(
                          title: 'YouTube LIVE', icon: Icons.play_circle_fill,
                          onTap: () => openConnection(context, 'YouTube LIVE'))),
                        const SizedBox(width: 14),
                        Expanded(child: PlatformCard(
                          title: 'LIVE BERSAMAAN', icon: Icons.cast,
                          onTap: () => openConnection(context, 'TikTok + YouTube'))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

void openStudio(BuildContext context, String platform) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => StudioPage(platform: platform)));
}

void openConnection(BuildContext context, String platform) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => AccountConnectionPage(platform: platform)));
}

class AccountConnectionPage extends StatefulWidget {
  const AccountConnectionPage({super.key, required this.platform});
  final String platform;

  @override
  State<AccountConnectionPage> createState() => _AccountConnectionPageState();
}

class _AccountConnectionPageState extends State<AccountConnectionPage> {
  bool tiktokConnected = false;
  bool youtubeConnected = false;

  bool get needsTikTok => widget.platform != 'YouTube LIVE';
  bool get needsYouTube => widget.platform != 'TikTok LIVE';
  bool get ready => (!needsTikTok || tiktokConnected) &&
      (!needsYouTube || youtubeConnected);

  void showSetupNotice(String service) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: Text(service == 'TikTok' ? 'Hubungkan via QR TikTok' : 'Hubungkan $service'),
        content: Text(
          'QR resmi TikTok akan dibuat melalui Login Kit QR Authorization v2 setelah aplikasi NOVA terdaftar. Saat ini backend dan kredensial developer belum dikonfigurasi. '
          'Backend aman diperlukan untuk membuat QR, memeriksa status pemindaian, dan menukar kode otorisasi. '
          'Status akun tidak akan ditandai terhubung sebelum otorisasi sungguhan berhasil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('MENGERTI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: panel,
      title: const Text('HUBUNGKAN AKUN'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.link, size: 42, color: novaBlue),
              const SizedBox(height: 12),
              const Text('SAMBUNGKAN SEBELUM LIVE',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Tujuan siaran: ${widget.platform}',
                style: const TextStyle(color: Colors.white60)),
              const SizedBox(height: 22),
              if (needsTikTok) _connectionTile(
                'TikTok', tiktokConnected,
                () => showSetupNotice('TikTok')),
              if (needsYouTube) _connectionTile(
                'YouTube', youtubeConnected,
                () => showSetupNotice('YouTube')),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: ready
                    ? () => openStudio(context, widget.platform)
                    : null,
                  icon: const Icon(Icons.live_tv),
                  label: const Text('MASUK KE LIVE STUDIO'),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tombol studio aktif setelah akun tujuan benar-benar terhubung. '
                'Jangan masukkan kata sandi TikTok atau Google langsung ke NOVA.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _connectionTile(String service, bool connected, VoidCallback onTap) =>
    Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: panel, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: connected ? Colors.green : novaBlue.withValues(alpha: .45)),
      ),
      child: ListTile(
        leading: Icon(
          service == 'TikTok' ? Icons.music_note : Icons.play_circle_fill,
          color: novaBlue, size: 30,
        ),
        title: Text('Akun $service',
          style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(connected ? 'Terhubung' : 'Belum terhubung • Menunggu konfigurasi OAuth'),
        trailing: OutlinedButton(
          onPressed: connected ? null : onTap,
          child: Text(connected ? 'TERHUBUNG' : (service == 'TikTok' ? 'HUBUNGKAN VIA QR' : 'HUBUNGKAN DENGAN YOUTUBE')),
        ),
      ),
    );
}

class PlatformCard extends StatelessWidget {
  const PlatformCard({super.key, required this.title, required this.icon, required this.onTap});
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 145,
          decoration: BoxDecoration(
            color: panel, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: novaBlue.withValues(alpha: .55))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 38, color: novaBlue),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key, required this.platform});
  final String platform;

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  String scene = 'Scene 1';
  bool mic = true;
  bool camera = true;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: panel,
          title: const Text('NOVA  /  LIVE STUDIO',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          actions: [
            Center(child: Text(widget.platform, style: const TextStyle(color: novaBlue))),
            const SizedBox(width: 16),
            IconButton(
              tooltip: 'NOVA SUPER HD GRAPHICS',
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const GraphicsPage())),
              icon: const Icon(Icons.high_quality, color: novaBlue)),
            const SizedBox(width: 8),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(width: 150, child: StudioPanel(title: 'SCENES', child: Column(
              children: [
                for (final s in ['Scene 1', 'Scene 2', 'Starting Soon'])
                  ListTile(dense: true, selected: scene == s,
                    selectedTileColor: novaBlue.withValues(alpha: .18),
                    title: Text(s, style: const TextStyle(fontSize: 12)),
                    onTap: () => setState(() => scene = s)),
                const Divider(),
                const Text('SOURCES', style: TextStyle(color: Colors.white54)),
                const ListTile(dense: true, leading: Icon(Icons.videocam, size: 17), title: Text('Camera', style: TextStyle(fontSize: 12))),
                const ListTile(dense: true, leading: Icon(Icons.desktop_windows, size: 17), title: Text('Screen', style: TextStyle(fontSize: 12))),
                const ListTile(dense: true, leading: Icon(Icons.image, size: 17), title: Text('Overlay', style: TextStyle(fontSize: 12))),
              ],
            ))),
            const SizedBox(width: 10),
            Expanded(flex: 5, child: Column(children: [
              Expanded(child: Container(
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: panel2)),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.live_tv, size: 48, color: Colors.white24),
                  SizedBox(height: 8),
                  Text('LIVE PREVIEW', style: TextStyle(color: Colors.white54, letterSpacing: 2)),
                  Text('Camera / screen preview will appear here',
                    style: TextStyle(color: Colors.white30, fontSize: 11)),
                ]),
              )),
              const SizedBox(height: 10),
              StudioPanel(title: 'AUDIO & CONTROLS', child: Row(
                children: [
                  Expanded(child: SwitchListTile(
                    dense: true, contentPadding: EdgeInsets.zero,
                    title: const Text('Microphone', style: TextStyle(fontSize: 12)),
                    value: mic, onChanged: (v) => setState(() => mic = v))),
                  Expanded(child: SwitchListTile(
                    dense: true, contentPadding: EdgeInsets.zero,
                    title: const Text('Camera', style: TextStyle(fontSize: 12)),
                    value: camera, onChanged: (v) => setState(() => camera = v))),
                  FilledButton.icon(onPressed: null,
                    icon: const Icon(Icons.circle, color: Colors.white54),
                    label: const Text('START LIVE')),
                ],
              )),
            ])),
            const SizedBox(width: 10),
            SizedBox(width: 205, child: StudioPanel(title: 'LIVE CHAT', child: const Center(
              child: Text('Chat platform belum terhubung', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12))))),
          ]),
        ),
      );
}

class StudioPanel extends StatelessWidget {
  const StudioPanel({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: novaBlue, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
          const Divider(color: Colors.white12),
          Expanded(child: child),
        ]),
      );
}

class GraphicsPage extends StatefulWidget {
  const GraphicsPage({super.key});
  @override
  State<GraphicsPage> createState() => _GraphicsPageState();
}

class _GraphicsPageState extends State<GraphicsPage> {
  String quality = 'SUPER HD';
  double fps = 60;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('NOVA SUPER HD GRAPHICS')),
        body: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(padding: const EdgeInsets.all(20), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GRAPHICS PROFILE', style: TextStyle(color: novaBlue, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                for (final q in ['BALANCED', 'HIGH', 'SUPER HD', 'ULTRA HD'])
                  ChoiceChip(label: Text(q), selected: quality == q,
                    onSelected: (_) => setState(() => quality = q)),
              ]),
              const SizedBox(height: 24),
              Text('Target FPS: ${fps.round()}'),
              Slider(value: fps, min: 30, max: 120, divisions: 3,
                onChanged: (v) => setState(() => fps = v)),
              const SizedBox(height: 12),
              const Text('Catatan kompatibilitas', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Pengaturan ini menyiapkan profil kualitas preview dan output streaming NOVA. Peningkatan grafis langsung di dalam game/aplikasi lain hanya dapat dilakukan bila didukung oleh Android, vendor perangkat, atau game tersebut.',
                style: TextStyle(color: Colors.white60, height: 1.4)),
              const Spacer(),
              const Text('Profil dipilih tersimpan selama sesi aplikasi.',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          )),
        )),
      );
}
