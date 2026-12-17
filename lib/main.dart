import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:screen_share_plugin/screen_share_plugin.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/services.dart';

const novaBlue = Color(0xFF268BFF);
const panel = Color(0xFF171C26);
const panel2 = Color(0xFF202837);
const bg = Color(0xFF090D14);
const novaApiBaseUrl = String.fromEnvironment('NOVA_API_BASE_URL');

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
                    SizedBox(
                      width: 360,
                      child: PlatformCard(
                        title: 'TIKTOK LIVE',
                        icon: Icons.music_note,
                        onTap: () => openConnection(context, 'TikTok LIVE'),
                      ),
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
  String tiktokDisplayName = 'TikTok';

  bool get needsTikTok => widget.platform != 'YouTube LIVE';
  bool get needsYouTube => widget.platform != 'TikTok LIVE';
  bool get ready => (!needsTikTok || tiktokConnected) &&
      (!needsYouTube || youtubeConnected);

  void showSetupNotice(String service) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: Text('Hubungkan $service'),
        content: Text(
          'Koneksi resmi $service belum diaktifkan. NOVA perlu konfigurasi aplikasi developer, '
          'redirect URI, dan layanan backend yang aman sebelum proses otorisasi bisa dijalankan. '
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
                tiktokDisplayName, tiktokConnected,
                () async {
                  final name = await Navigator.of(context).push<String>(MaterialPageRoute(
                    builder: (_) => const TikTokQrPage()));
                  if (name != null && mounted) setState(() {
                    tiktokConnected = true;
                    tiktokDisplayName = name;
                  });
                }),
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
          child: Text(connected ? 'TERHUBUNG' : 'HUBUNGKAN DENGAN $service'),
        ),
      ),
    );
}


class TikTokQrPage extends StatefulWidget {
  const TikTokQrPage({super.key});
  @override
  State<TikTokQrPage> createState() => _TikTokQrPageState();
}
class _TikTokQrPageState extends State<TikTokQrPage> {
  String? sessionId, qrUrl, error, connectedName;
  String status = 'Meminta QR resmi dari TikTok...';
  Timer? poller;
  bool busy = true;
  bool checking = false;
  @override
  void initState() { super.initState(); _createQr(); }
  @override
  void dispose() { poller?.cancel(); super.dispose(); }
  Future<void> _createQr() async {
    if (novaApiBaseUrl.isEmpty) {
      setState(() { busy = false; error = 'Server NOVA belum dikonfigurasi.'; });
      return;
    }
    try {
      final response = await http.post(Uri.parse(novaApiBaseUrl + '/api/tiktok/qr'))
          .timeout(const Duration(seconds: 20));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) throw Exception(data['error'] ?? 'Gagal meminta QR');
      if (!mounted) return;
      setState(() {
        sessionId = data['session_id'] as String?;
        qrUrl = data['qr_url'] as String?;
        status = 'Menunggu pemindaian QR';
        busy = false;
      });
      if (sessionId != null) poller = Timer.periodic(
        const Duration(seconds: 3), (_) => _checkStatus());
    } catch (e) {
      if (mounted) setState(() { busy = false; error = e.toString(); });
    }
  }
  Future<void> _checkStatus() async {
    final id = sessionId;
    if (id == null || connectedName != null || checking) return;
    checking = true;
    try {
      final response = await http.get(
        Uri.parse(novaApiBaseUrl + '/api/tiktok/qr/' + id))
        .timeout(const Duration(seconds: 12));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 404 || response.statusCode == 410) {
        poller?.cancel();
        if (mounted) setState(() => status = 'QR kedaluwarsa. Buat QR baru.');
        return;
      }
      if (response.statusCode == 409) {
        poller?.cancel();
        if (mounted) setState(() => status = 'Verifikasi QR ditolak. Buat QR baru.');
        return;
      }
      if (response.statusCode != 200) throw Exception(data['error'] ?? 'Gagal memeriksa QR');
      final next = data['status'] as String? ?? 'new';
      if (!mounted) return;
      if (next == 'confirmed') {
        poller?.cancel();
        setState(() {
          connectedName = data['display_name'] as String? ?? 'Akun TikTok';
          status = 'Akun berhasil terhubung';
        });
      } else if (next == 'expired') {
        poller?.cancel();
        setState(() => status = 'QR kedaluwarsa. Buat QR baru.');
      } else {
        setState(() => status = next == 'scanned'
          ? 'QR dipindai — menunggu konfirmasi' : 'Menunggu pemindaian QR');
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      checking = false;
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: panel, title: const Text('HUBUNGKAN TIKTOK VIA QR')),
    body: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Padding(padding: const EdgeInsets.all(24), child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 240, height: 240,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Center(child: busy ? const CircularProgressIndicator(color: novaBlue)
              : qrUrl != null ? QrImageView(data: qrUrl!, version: QrVersions.auto,
                  size: 220, backgroundColor: Colors.white)
              : const Icon(Icons.qr_code_2, size: 90, color: Colors.black38))),
          const SizedBox(width: 28),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('SCAN DENGAN APLIKASI TIKTOK',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: novaBlue)),
              const SizedBox(height: 12),
              const Text('1. Buka TikTok di HP.\n2. Buka pemindai QR TikTok.\n3. Pindai kode di samping.\n4. Konfirmasi izin login.'),
              const SizedBox(height: 14),
              Text(status, style: const TextStyle(color: novaBlue, fontWeight: FontWeight.bold)),
              if (error != null) Padding(padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 11))),
              if (connectedName != null) Padding(padding: const EdgeInsets.only(top: 12),
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(connectedName),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('SELESAI — MASUKKAN AKUN'))),
              if ((qrUrl == null || status.startsWith('QR kedaluwarsa') || status.startsWith('Verifikasi QR ditolak')) && !busy) Padding(padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton(onPressed: () {
                  poller?.cancel();
                  setState(() { error = null; busy = true; qrUrl = null; sessionId = null; status = 'Meminta QR baru...'; });
                  _createQr();
                }, child: Text(qrUrl == null ? 'COBA LAGI' : 'BUAT QR BARU'))),
            ])),
        ],
      )),
    )),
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
  final List<String> scenes = ['Scene 1', 'Scene 2', 'Starting Soon'];
  final Map<String, List<String>> sceneSources = {
    'Scene 1': ['Camera'],
    'Scene 2': ['Screen Capture'],
    'Starting Soon': ['Overlay'],
  };
  String scene = 'Scene 1';
  bool camera = true;

  Future<void> addScene() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Tambah scene'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama scene baru'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: const Text('BATAL')),
          FilledButton(onPressed: () =>
            Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('TAMBAH')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || scenes.contains(name)) return;
    setState(() {
      scenes.add(name);
      sceneSources[name] = [];
      scene = name;
    });
  }

  Future<void> renameScene(String oldName) async {
    final controller = TextEditingController(text: oldName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Ubah nama scene'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama scene'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: const Text('BATAL')),
          FilledButton(onPressed: () =>
            Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('SIMPAN')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty || name == oldName ||
        (scenes.contains(name) && name != oldName)) return;
    setState(() {
      final index = scenes.indexOf(oldName);
      scenes[index] = name;
      sceneSources[name] = sceneSources.remove(oldName)!;
      if (scene == oldName) scene = name;
    });
  }

  Future<void> addSource() async {
    const choices = ['Camera', 'Screen Capture', 'Image Overlay', 'Text Overlay'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (sheetContext) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('TAMBAH SUMBER')),
          for (final item in choices)
            ListTile(leading: Icon(
              item == 'Camera' ? Icons.videocam :
              item == 'Screen Capture' ? Icons.desktop_windows :
              item == 'Image Overlay' ? Icons.image : Icons.title,
              color: novaBlue),
              title: Text(item),
              onTap: () => Navigator.pop(sheetContext, item)),
        ],
      )),
    );
    if (selected == null) return;
    if (sceneSources[scene]!.contains(selected)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$selected sudah ada di scene ini.')));
      return;
    }
    setState(() => sceneSources[scene]!.add(selected));
  }

  void removeSource(String source) {
    setState(() => sceneSources[scene]!.remove(source));
  }

  void removeScene(String name) {
    if (scenes.length <= 1) return;
    setState(() {
      scenes.remove(name);
      sceneSources.remove(name);
      if (scene == name) scene = scenes.first;
    });
  }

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
            SizedBox(width: 190, child: StudioPanel(title: 'SCENES & SOURCES', child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  const Expanded(child: Text('SCENES',
                    style: TextStyle(color: Colors.white54, fontSize: 10))),
                  IconButton(tooltip: 'Tambah scene', visualDensity: VisualDensity.compact,
                    onPressed: addScene, icon: const Icon(Icons.add, size: 18)),
                ]),
                Expanded(flex: 5, child: ListView(
                  children: [
                    for (final s in scenes)
                      ListTile(
                        dense: true,
                        selected: scene == s,
                        selectedTileColor: novaBlue.withValues(alpha: .18),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                        title: Text(s, style: const TextStyle(fontSize: 11)),
                        trailing: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          iconSize: 17,
                          onSelected: (action) {
                            if (action == 'rename') renameScene(s);
                            if (action == 'delete') removeScene(s);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'rename',
                              child: Text('Ubah nama')),
                            if (scenes.length > 1)
                              const PopupMenuItem(value: 'delete',
                                child: Text('Hapus scene')),
                          ],
                        ),
                        onTap: () => setState(() => scene = s),
                      ),
                  ],
                )),
                const Divider(),
                Row(children: [
                  const Expanded(child: Text('SOURCES',
                    style: TextStyle(color: Colors.white54, fontSize: 10))),
                  IconButton(tooltip: 'Tambah sumber', visualDensity: VisualDensity.compact,
                    onPressed: addSource, icon: const Icon(Icons.add, size: 18)),
                ]),
                Expanded(flex: 4, child: ListView(
                  children: [
                    for (final source in sceneSources[scene]!)
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Icon(
                          source == 'Camera' ? Icons.videocam :
                          source == 'Screen Capture' ? Icons.desktop_windows :
                          source == 'Image Overlay' ? Icons.image : Icons.title,
                          size: 17, color: novaBlue),
                        title: Text(source, style: const TextStyle(fontSize: 10)),
                        trailing: IconButton(
                          tooltip: 'Hapus sumber',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close, size: 14),
                          onPressed: () => removeSource(source),
                        ),
                      ),
                    if (sceneSources[scene]!.isEmpty)
                      const Padding(padding: EdgeInsets.all(8),
                        child: Text('Belum ada sumber',
                          style: TextStyle(color: Colors.white30, fontSize: 10))),
                  ],
                )),
              ],
            ))),
            const SizedBox(width: 10),
            Expanded(flex: 5, child: Column(children: [
              Expanded(child: Container(
                width: double.infinity,
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: panel2)),
                child: sceneSources[scene]!.contains('Camera') && camera
                    ? const LiveCameraPreview()
                    : sceneSources[scene]!.contains('Screen Capture')
                        ? const LiveScreenPreview()
                        : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.live_tv, size: 48, color: Colors.white24),
                            const SizedBox(height: 8),
                            const Text('LIVE PREVIEW', style: TextStyle(color: Colors.white54, letterSpacing: 2)),
                            const Text('Tambahkan sumber Camera atau Screen Capture.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white30, fontSize: 11)),
                          ]),
              )),
              const SizedBox(height: 10),
              StudioPanel(title: 'AUDIO & CONTROLS', child: Row(
                children: [
                  const Expanded(child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.mic_off, color: Colors.white38, size: 20),
                    title: Text('Microphone belum aktif',
                      style: TextStyle(fontSize: 11, color: Colors.white60)),
                    subtitle: Text('Input audio belum terhubung ke output siaran.',
                      style: TextStyle(fontSize: 9, color: Colors.white38)),
                  )),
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


class LiveCameraPreview extends StatefulWidget {
  const LiveCameraPreview({super.key});
  @override
  State<LiveCameraPreview> createState() => _LiveCameraPreviewState();
}

class _LiveCameraPreviewState extends State<LiveCameraPreview>
    with WidgetsBindingObserver {
  CameraController? controller;
  String? error;
  bool loading = true;
  bool starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startCamera();
  }

  Future<void> startCamera() async {
    if (starting) return;
    starting = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw Exception('Kamera tidak ditemukan.');
      final selected = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final next = CameraController(selected, ResolutionPreset.high, enableAudio: false);
      await next.initialize();
      if (!mounted) {
        await next.dispose();
        return;
      }
      controller = next;
      setState(() { loading = false; error = null; });
    } catch (e) {
      if (mounted) setState(() { loading = false; error = 'Kamera tidak dapat dibuka: $e'; });
    } finally {
      starting = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      final current = controller;
      controller = null;
      if (mounted) setState(() { loading = true; });
      current?.dispose();
    } else if (state == AppLifecycleState.resumed && controller == null) {
      if (mounted) setState(() { loading = true; error = null; });
      startCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = controller;
    if (loading) return const Center(child: CircularProgressIndicator(color: novaBlue));
    if (error != null || current == null || !current.value.isInitialized) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.videocam_off, size: 40, color: Colors.white38),
          const SizedBox(height: 8),
          Text(error ?? 'Preview kamera belum tersedia.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
          TextButton(onPressed: () {
            setState(() { loading = true; error = null; });
            startCamera();
          }, child: const Text('COBA LAGI')),
        ]),
      ));
    }
    final size = current.value.previewSize!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.height,
            height: size.width,
            child: CameraPreview(current),
          ),
        ),
      ),
    );
  }
}


class LiveScreenPreview extends StatefulWidget {
  const LiveScreenPreview({super.key});
  @override
  State<LiveScreenPreview> createState() => _LiveScreenPreviewState();
}

class _LiveScreenPreviewState extends State<LiveScreenPreview> {
  final RTCVideoRenderer renderer = RTCVideoRenderer();
  bool initializing = true;
  bool sharing = false;
  bool starting = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await renderer.initialize();
    } catch (e) {
      error = 'Preview layar gagal disiapkan: ' + e.toString();
    }
    if (mounted) setState(() { initializing = false; });
  }

  Future<void> _start([dynamic source]) async {
    if (starting || sharing) return;
    setState(() { starting = true; error = null; });
    try {
      final stream = await ScreenSharePlugin.startScreenShare(
        source: source,
        options: const ScreenShareOptions(audio: false),
        onStopped: () {
          if (mounted) setState(() {
            sharing = false;
            renderer.srcObject = null;
          });
        },
      );
      if (!mounted) {
        await ScreenSharePlugin.stopScreenShare();
        return;
      }
      renderer.srcObject = stream;
      setState(() { sharing = true; starting = false; });
    } on ScreenShareException catch (e) {
      if (mounted) setState(() {
        error = e.code == 'PERMISSION_DENIED'
          ? 'Izin berbagi layar ditolak.'
          : 'Screen Capture gagal: ' + e.code;
        starting = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        error = 'Screen Capture gagal: ' + e.toString();
        starting = false;
      });
    }
  }

  Future<void> _chooseDesktopSource() async {
    try {
      final sources = await ScreenSharePlugin.getSources(
        types: [SourceType.Screen, SourceType.Window],
      );
      if (!mounted) return;
      if (sources.isEmpty) {
        setState(() => error = 'Tidak ada layar atau jendela yang tersedia.');
        return;
      }
      final chosen = await showDialog<dynamic>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: panel,
          title: const Text('PILIH LAYAR ATAU JENDELA'),
          content: SizedBox(
            width: 420,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final source in sources)
                  ListTile(
                    leading: const Icon(Icons.desktop_windows, color: novaBlue),
                    title: Text(source.name),
                    onTap: () => Navigator.pop(dialogContext, source),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('BATAL'),
            ),
          ],
        ),
      );
      if (chosen != null) await _start(chosen);
    } catch (e) {
      if (mounted) setState(() {
        error = 'Daftar layar tidak dapat dibuka: ' + e.toString();
      });
    }
  }

  Future<void> _stop() async {
    await ScreenSharePlugin.stopScreenShare();
    if (mounted) setState(() {
      sharing = false;
      renderer.srcObject = null;
    });
  }

  @override
  void dispose() {
    if (sharing) ScreenSharePlugin.stopScreenShare();
    renderer.srcObject = null;
    renderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (initializing) {
      return const Center(child: CircularProgressIndicator(color: novaBlue));
    }
    if (sharing) {
      return Stack(fit: StackFit.expand, children: [
        RTCVideoView(renderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitContain),
        Positioned(
          right: 12, top: 12,
          child: FilledButton.icon(
            onPressed: _stop,
            icon: const Icon(Icons.stop_circle),
            label: const Text('STOP SHARE'),
          ),
        ),
      ]);
    }
    return Center(child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.screen_share, size: 48, color: Colors.white38),
        const SizedBox(height: 10),
        const Text('SCREEN CAPTURE',
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Tekan tombol untuk meminta izin berbagi layar dari sistem.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white38, fontSize: 11)),
        if (error != null) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(error!, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.orangeAccent, fontSize: 11)),
        ),
        if (ScreenSharePlugin.supportsSourceSelection) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: starting ? null : _chooseDesktopSource,
            icon: const Icon(Icons.desktop_windows),
            label: const Text('PILIH LAYAR / JENDELA'),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: starting ? null : _start,
          icon: starting
            ? const SizedBox(width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.screen_share),
          label: Text(starting ? 'MEMULAI...' : 'MULAI BAGIKAN LAYAR'),
        ),
      ]),
    ));
  }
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
