import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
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

void openStudio(BuildContext context, String platform, {String accountName = 'Akun TikTok'}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => StudioPage(platform: platform, accountName: accountName)));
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
                    ? () => openStudio(context, widget.platform,
                        accountName: needsTikTok ? tiktokDisplayName : widget.platform)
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
    final configuredUrl = novaApiBaseUrl.trim();
    if (configuredUrl.isEmpty) {
      if (!mounted) return;
      setState(() {
        busy = false;
        qrUrl = null;
        error = 'QR resmi belum tersedia. APK ini dibuat tanpa alamat backend NOVA. Backend HTTPS dan konfigurasi TikTok Login Kit harus disiapkan terlebih dahulu.';
      });
      return;
    }
    try {
      final baseUri = Uri.parse(configuredUrl);
      if (baseUri.scheme != 'https' || baseUri.host.isEmpty) {
        throw Exception('Alamat backend harus berupa URL HTTPS yang valid.');
      }
      final response = await http.post(baseUri.resolve('/api/tiktok/qr'))
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Respons backend NOVA tidak valid.');
      }
      final data = decoded;
      if (response.statusCode != 200) {
        throw Exception(data['error'] ?? 'Backend gagal meminta QR TikTok.');
      }
      final receivedSessionId = data['session_id'];
      final receivedQrUrl = data['qr_url'];
      if (receivedSessionId is! String || receivedSessionId.isEmpty ||
          receivedQrUrl is! String || receivedQrUrl.isEmpty) {
        throw Exception('Backend tidak mengirim session ID dan QR URL resmi.');
      }
      final parsedQrUrl = Uri.tryParse(receivedQrUrl);
      // TikTok's official QR Login Kit returns an aweme://authorize deep link,
      // not an HTTPS URL. Accept only that exact trusted URI shape.
      if (parsedQrUrl == null || parsedQrUrl.scheme != 'aweme' ||
          parsedQrUrl.host != 'authorize' ||
          !parsedQrUrl.queryParameters.containsKey('client_ticket')) {
        throw Exception('Tautan QR resmi TikTok tidak valid.');
      }
      if (!mounted) return;
      setState(() {
        sessionId = receivedSessionId;
        qrUrl = receivedQrUrl;
        error = null;
        status = 'Menunggu pemindaian QR';
        busy = false;
      });
      poller?.cancel();
      poller = Timer.periodic(
        const Duration(seconds: 3), (_) => _checkStatus());
    } catch (e) {
      if (mounted) setState(() {
        busy = false;
        qrUrl = null;
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }
  Future<void> _checkStatus() async {
    final id = sessionId;
    if (id == null || connectedName != null || checking) return;
    checking = true;
    try {
      final baseUri = Uri.parse(novaApiBaseUrl.trim());
      final response = await http.get(
        baseUri.resolve('/api/tiktok/qr/${Uri.encodeComponent(id)}'))
        .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Respons status backend NOVA tidak valid.');
      }
      final data = decoded;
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
  const StudioPage({super.key, required this.platform, this.accountName = 'Akun TikTok'});
  final String platform;
  final String accountName;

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
  bool performanceMode = true;
  // Selected canvas format; the app window itself stays landscape.
  bool portraitOutput = false;
  Uint8List? chromaImageBytes;
  final Map<String, List<Uint8List>> sceneOverlayImages = {};
  final Map<String, List<String>> sceneOverlayNames = {};
  List<Uint8List> get currentOverlayImages => sceneOverlayImages.putIfAbsent(scene, () => []);
  List<String> get currentOverlayNames => sceneOverlayNames.putIfAbsent(scene, () => []);
  Uint8List? chromaOriginalBytes;
  Color chromaColor = const Color(0xFF00FF00);
  Color chromaBackdropColor = const Color(0xFF101827);
  double chromaTolerance = 0.32;
  double chromaSoftness = 0.12;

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
      if (sceneOverlayImages.containsKey(oldName)) sceneOverlayImages[name] = sceneOverlayImages.remove(oldName)!;
      if (sceneOverlayNames.containsKey(oldName)) sceneOverlayNames[name] = sceneOverlayNames.remove(oldName)!;
      if (scene == oldName) scene = name;
    });
  }

  Future<void> addSource() async {
    const choices = ['Camera', 'Screen Capture', 'Image Overlay', 'Remove Background', 'Green Screen Image', 'Text Overlay'];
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
              item == 'Image Overlay' ? Icons.image :
              item == 'Remove Background' ? Icons.auto_fix_off : Icons.title,
              color: novaBlue),
              title: Text(item),
              onTap: () => Navigator.pop(sheetContext, item)),
        ],
      )),
    );
    if (selected == null) return;
    if (selected == 'Green Screen Image') {
      await _pickChromaImage();
      return;
    }
    if (selected == 'Image Overlay') {
      await _pickOverlayImages();
      return;
    }
    if (selected == 'Remove Background') {
      await _removeImageBackground();
      return;
    }
    if (sceneSources[scene]!.contains(selected)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$selected sudah ada di scene ini.')));
      return;
    }
    setState(() => sceneSources[scene]!.add(selected));
  }

  Future<void> _pickOverlayImages() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 100);
    if (files.isEmpty) return;
    try {
      final bytes = <Uint8List>[];
      final names = <String>[];
      for (final file in files) {
        bytes.add(await file.readAsBytes());
        names.add(file.name);
      }
      if (!mounted) return;
      setState(() {
        currentOverlayImages.addAll(bytes);
        currentOverlayNames.addAll(names);
        if (!sceneSources[scene]!.contains('Image Overlay')) {
          sceneSources[scene]!.add('Image Overlay');
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${files.length} gambar ditambahkan ke overlay.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat gambar: $e')));
    }
  }

  Future<void> _manageOverlayImages() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          backgroundColor: panel,
          title: Text('IMAGE OVERLAY (${currentOverlayImages.length})'),
          content: SizedBox(
            width: 460,
            child: currentOverlayImages.isEmpty
              ? const Text('Belum ada gambar. Tambahkan beberapa gambar sekaligus.')
              : SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: currentOverlayImages.length,
                    itemBuilder: (context, index) => ListTile(
                      leading: Image.memory(currentOverlayImages[index], width: 54, height: 42, fit: BoxFit.contain),
                      title: Text(currentOverlayNames[index], maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Layer ${index + 1}'),
                      trailing: IconButton(
                        tooltip: 'Hapus gambar',
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          setState(() {
                            currentOverlayImages.removeAt(index);
                            currentOverlayNames.removeAt(index);
                            if (currentOverlayImages.isEmpty) {
                              sceneSources[scene]!.remove('Image Overlay');
                            }
                          });
                          refresh(() {});
                        },
                      ),
                    ),
                  ),
                ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _pickOverlayImages();
              },
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('TAMBAH GAMBAR'),
            ),
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('SELESAI')),
          ],
        ),
      ),
    );
  }

  Future<void> _removeImageBackground() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (file == null) return;
    final segmenter = SelfieSegmenter(
      mode: SegmenterMode.single,
      enableRawSizeMask: false,
    );
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menganalisis objek dan menghapus latar...')));
      }
      final input = InputImage.fromFilePath(file.path);
      final mask = await segmenter.processImage(input);
      if (mask == null) throw Exception('Objek utama tidak terdeteksi.');
      final decoded = img.decodeImage(await file.readAsBytes());
      if (decoded == null) throw Exception('Format gambar tidak didukung.');
      final maskWidth = mask.width;
      final maskHeight = mask.height;
      final confidence = mask.confidences;
      for (var y = 0; y < decoded.height; y++) {
        final my = (y * maskHeight / decoded.height).floor().clamp(0, maskHeight - 1);
        for (var x = 0; x < decoded.width; x++) {
          final mx = (x * maskWidth / decoded.width).floor().clamp(0, maskWidth - 1);
          final index = my * maskWidth + mx;
          final alpha = confidence[index].clamp(0.0, 1.0);
          final pixel = decoded.getPixel(x, y);
          pixel.a = (pixel.a * alpha).round();
        }
      }
      final png = Uint8List.fromList(img.encodePng(decoded));
      if (!mounted) return;
      setState(() {
        currentOverlayImages.add(png);
        currentOverlayNames.add('${file.name} (latar dihapus)');
        if (!sceneSources[scene]!.contains('Image Overlay')) {
          sceneSources[scene]!.add('Image Overlay');
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Latar berhasil diproses. Gambar transparan ditambahkan ke scene.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus latar: $e')));
      }
    } finally {
      await segmenter.close();
    }
  }

  Future<void> _pickChromaImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (file == null) return;
    try {
      chromaOriginalBytes = await file.readAsBytes();
      await _reprocessChromaImage();
      if (!mounted) return;
      setState(() {
        if (!sceneSources[scene]!.contains('Green Screen Image')) {
          sceneSources[scene]!.add('Green Screen Image');
        }
      });
      await _showChromaSettings();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses gambar: $e')));
    }
  }

  Future<void> _showChromaSettings() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, updateDialog) => AlertDialog(
          backgroundColor: panel,
          title: const Text('GREEN SCREEN / CHROMA KEY'),
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Align(alignment: Alignment.centerLeft, child: Text('Warna yang dihapus')),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final entry in <String, Color>{
                  'Hijau': const Color(0xFF00FF00),
                  'Biru': const Color(0xFF0000FF),
                  'Magenta': const Color(0xFFFF00FF),
                }.entries)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: entry.value, radius: 8),
                    label: Text(entry.key),
                    selected: chromaColor == entry.value,
                    onSelected: (_) async {
                      setState(() => chromaColor = entry.value);
                      updateDialog(() {});
                      await _reprocessChromaImage();
                    }),
              ]),
              const SizedBox(height: 14),
              const Align(alignment: Alignment.centerLeft, child: Text('Warna latar pengganti')),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final entry in <String, Color>{
                  'Gelap': const Color(0xFF101827),
                  'Putih': Colors.white,
                  'Biru': const Color(0xFF164B9A),
                  'Ungu': const Color(0xFF552A83),
                  'Hitam': Colors.black,
                }.entries)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: entry.value, radius: 8),
                    label: Text(entry.key),
                    selected: chromaBackdropColor == entry.value,
                    onSelected: (_) => setState(() => chromaBackdropColor = entry.value)),
              ]),
              Align(alignment: Alignment.centerLeft, child: TextButton.icon(
                onPressed: () async {
                  final hex = TextEditingController(
                    text: chromaColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase());
                  final value = await showDialog<String>(
                    context: dialogContext,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: panel,
                      title: const Text('WARNA KUSTOM (HEX)'),
                      content: TextField(
                        controller: hex,
                        maxLength: 6,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(prefixText: '#', hintText: '00FF00'),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, hex.text), child: const Text('PAKAI')),
                      ],
                    ),
                  );
                  hex.dispose();
                  if (value == null) return;
                  final parsed = int.tryParse(value.replaceAll('#', ''), radix: 16);
                  if (parsed == null || value.replaceAll('#', '').length != 6) return;
                  setState(() => chromaColor = Color(0xFF000000 | parsed));
                  updateDialog(() {});
                  await _reprocessChromaImage();
                },
                icon: const Icon(Icons.colorize, size: 16),
                label: const Text('Pilih warna kustom'))),
              const SizedBox(height: 12),
              Text('Tolerance: ${chromaTolerance.toStringAsFixed(2)}'),
              Slider(value: chromaTolerance, min: 0.05, max: 0.8,
                onChanged: (v) async {
                  setState(() => chromaTolerance = v);
                  updateDialog(() {});
                  await _reprocessChromaImage();
                }),
              Text('Smoothness: ${chromaSoftness.toStringAsFixed(2)}'),
              Slider(value: chromaSoftness, min: 0.01, max: 0.5,
                onChanged: (v) async {
                  setState(() => chromaSoftness = v);
                  updateDialog(() {});
                  await _reprocessChromaImage();
                }),
              const Text('Warna terpilih dibuat transparan pada gambar overlay.',
                style: TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: const Text('SELESAI')),
          ],
        ),
      ),
    );
  }

  Future<void> _reprocessChromaImage() async {
    final source = chromaOriginalBytes;
    if (source == null) return;
    final original = img.decodeImage(source);
    if (original == null) throw Exception('Format gambar tidak didukung.');
    final kr = chromaColor.red.toDouble();
    final kg = chromaColor.green.toDouble();
    final kb = chromaColor.blue.toDouble();
    final threshold = chromaTolerance * chromaTolerance;
    final edge = (chromaSoftness * chromaSoftness).clamp(0.0001, 1.0);
    for (final pixel in original) {
      final dr = (pixel.r - kr) / 255.0;
      final dg = (pixel.g - kg) / 255.0;
      final db = (pixel.b - kb) / 255.0;
      final distance = (dr * dr + dg * dg + db * db) / 3.0;
      final alpha = ((distance - threshold) / edge).clamp(0.0, 1.0);
      pixel.a = (pixel.a * alpha).round();
    }
    final processed = Uint8List.fromList(img.encodePng(original));
    if (mounted) setState(() => chromaImageBytes = processed);
  }

  void removeSource(String source) {
    setState(() {
      sceneSources[scene]!.remove(source);
      if (source == 'Image Overlay') {
        sceneOverlayImages.remove(scene);
        sceneOverlayNames.remove(scene);
      } else if (source == 'Green Screen Image') {
        chromaImageBytes = null;
        chromaOriginalBytes = null;
      }
    });
  }

  void removeScene(String name) {
    if (scenes.length <= 1) return;
    setState(() {
      scenes.remove(name);
      sceneSources.remove(name);
      sceneOverlayImages.remove(name);
      sceneOverlayNames.remove(name);
      if (scene == name) scene = scenes.first;
    });
  }

  void _showLiveOptimizer() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, updateDialog) => AlertDialog(
          backgroundColor: panel,
          title: const Row(children: [
            Icon(Icons.speed, color: novaBlue),
            SizedBox(width: 8),
            Text('NOVA LIVE OPTIMIZER'),
          ]),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: performanceMode,
                  activeColor: novaBlue,
                  title: const Text('Mode stabilitas'),
                  subtitle: const Text('Menggunakan resolusi preview kamera Medium untuk mengurangi beban pemrosesan.'),
                  onChanged: (value) {
                    setState(() => performanceMode = value);
                    updateDialog(() {});
                  },
                ),
                const Divider(color: Colors.white12),
                const Text('Mode aktif: prioritas stabilitas',
                  style: TextStyle(color: novaBlue, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text(
                  'NOVA belum dapat mengatur ping operator/Wi-Fi atau mengunci FPS game lain. Pengaturan ini hanya mengurangi beban preview kamera. Optimasi encoder dan jaringan siaran akan dihubungkan setelah jalur LIVE resmi tersedia.',
                  style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('SELESAI'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Column(children: [
      Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: const BoxDecoration(
          color: Color(0xFF05070B),
          border: Border(bottom: BorderSide(color: Colors.white12))),
        child: Row(children: [
          const Icon(Icons.bolt, color: novaBlue, size: 28),
          const SizedBox(width: 7),
          const Text('NOVA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          const Text(' LIVE STUDIO', style: TextStyle(fontSize: 14, color: novaBlue, fontWeight: FontWeight.w800)),
          const SizedBox(width: 18),
          const VerticalDivider(color: Colors.white24, indent: 10, endIndent: 10),
          const Icon(Icons.music_note, color: Colors.white, size: 20),
          const SizedBox(width: 4),
          const Text('TikTok', style: TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          const Icon(Icons.account_circle_outlined, color: Colors.white70),
          const SizedBox(width: 6),
          Text(widget.accountName, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(width: 14),
          IconButton(
            tooltip: 'Pengaturan',
            visualDensity: VisualDensity.compact,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Pengaturan studio akan dibuka di menu berikutnya.'))),
            icon: const Icon(Icons.settings, color: Colors.white70)),
        ]),
      ),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(9),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            width: 126,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)),
            child: Column(children: [
              _navItem(Icons.home_rounded, 'Beranda', true, () {}),
              _navItem(Icons.sports_esports, 'Game Panel', false, () =>
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Game Panel sedang disiapkan.')))),
              _navItem(Icons.auto_awesome, 'Grafis & Filter', false, () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GraphicsPage()))),
              _navItem(Icons.layers, 'Scene', false, () => _showSceneManager()),
              _navItem(Icons.videocam, 'Kamera', false, () => setState(() => camera = !camera)),
              _navItem(Icons.mic, 'Audio', false, () =>
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mikrofon belum terhubung ke output siaran.')))),
              _navItem(Icons.bar_chart, 'Performa', false, () => _showLiveOptimizer()),
              _navItem(Icons.settings, 'Pengaturan', false, () =>
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengaturan studio sedang disiapkan.')))),
              const Spacer(),
              _navItem(Icons.logout, 'Keluar', false, () => Navigator.of(context).popUntil((route) => route.isFirst)),
            ]),
          ),
          const SizedBox(width: 9),
          Expanded(flex: 6, child: Column(children: [
            Expanded(child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.black, borderRadius: BorderRadius.circular(13),
                border: Border.all(color: novaBlue.withValues(alpha: .35))),
              child: Center(child: AspectRatio(
                aspectRatio: portraitOutput ? 9 / 16 : 16 / 9,
                child: Stack(fit: StackFit.expand, children: [
                if (sceneSources[scene]!.contains('Green Screen Image') && chromaImageBytes != null) ...[
                  ColoredBox(color: chromaBackdropColor),
                  Center(child: Image.memory(chromaImageBytes!, fit: BoxFit.contain)),
                ] else if (sceneSources[scene]!.contains('Camera') && camera)
                  LiveCameraPreview(
                    key: ValueKey('nova-camera-$performanceMode'),
                    resolutionPreset: performanceMode ? ResolutionPreset.medium : ResolutionPreset.high,
                  )
                else if (sceneSources[scene]!.contains('Screen Capture'))
                  const LiveScreenPreview()
                else
                  Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.live_tv, size: 46, color: Colors.white24),
                    const SizedBox(height: 8),
                    const Text('NOVA LIVE PREVIEW', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.4)),
                    const SizedBox(height: 5),
                    Text('Scene: $scene', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    const Text('Tambahkan kamera, Screen Capture, atau gambar overlay.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white30, fontSize: 10)),
                  ]),
                if (sceneSources[scene]!.contains('Image Overlay'))
                  for (var i = 0; i < currentOverlayImages.length; i++)
                    Center(child: Image.memory(
                      currentOverlayImages[i],
                      key: ValueKey('nova-overlay-$i-${currentOverlayNames[i]}'),
                      fit: BoxFit.contain,
                      width: 180,
                      height: 180,
                    )),
                Positioned(left: 10, top: 10, child: _smallPill(Icons.videocam, 'Preview')),
                Positioned(right: 10, top: 10, child: _smallPill(Icons.hd, 'NOVA GRAPHICS')),
                ]),
              )),
            )),
            const SizedBox(height: 8),
            Container(
              height: 84,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13)),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('SCENE', style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(tooltip: 'Tambah scene', visualDensity: VisualDensity.compact,
                      onPressed: addScene, icon: const Icon(Icons.add, size: 17)),
                    IconButton(tooltip: 'Kelola sumber', visualDensity: VisualDensity.compact,
                      onPressed: addSource, icon: const Icon(Icons.add_box_outlined, size: 17)),
                    IconButton(tooltip: 'Kelola gambar overlay', visualDensity: VisualDensity.compact,
                      onPressed: _manageOverlayImages,
                      icon: const Icon(Icons.photo_library_outlined, size: 17)),
                  ]),
                  Expanded(child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final s in scenes)
                      Padding(padding: const EdgeInsets.only(right: 5), child: ChoiceChip(
                        label: Text(s, style: const TextStyle(fontSize: 10)),
                        selected: scene == s,
                        onSelected: (_) => setState(() => scene = s))),
                  ])),
                ])),
                const VerticalDivider(color: Colors.white12, indent: 5, endIndent: 5),
                _controlTile(Icons.mic_off, 'Mikrofon', false, null),
                _controlTile(Icons.volume_up, 'Audio', true, null),
                _controlTile(Icons.videocam, 'Kamera', camera, (v) => setState(() => camera = v)),
                _controlTile(Icons.auto_awesome, 'Efek', false, (v) =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GraphicsPage()))),
              ]),
            ),
            const SizedBox(height: 7),
            Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(11)),
              child: Row(children: [
                const Icon(Icons.signal_cellular_alt, color: Colors.greenAccent, size: 19),
                const SizedBox(width: 6),
                const Text('Format kanvas', style: TextStyle(fontSize: 10, color: Colors.white70)),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('16:9'), selected: !portraitOutput,
                  onSelected: (_) => setState(() => portraitOutput = false)),
                const SizedBox(width: 4),
                ChoiceChip(label: const Text('9:16'), selected: portraitOutput,
                  onSelected: (_) => setState(() => portraitOutput = true)),
                const VerticalDivider(color: Colors.white12, indent: 8, endIndent: 8),
                const Icon(Icons.memory, size: 17, color: Colors.white54),
                const SizedBox(width: 4),
                const Text('Performa perangkat', style: TextStyle(fontSize: 10, color: Colors.white54)),
                const Spacer(),
                const Icon(Icons.info_outline, size: 15, color: Colors.orangeAccent),
                const SizedBox(width: 5),
                const Text('LIVE belum tersedia — integrasi resmi diperlukan',
                  style: TextStyle(fontSize: 9, color: Colors.orangeAccent)),
              ]),
            ),
          ])),
          const SizedBox(width: 9),
          SizedBox(width: 218, child: Column(children: [
            Expanded(child: Container(
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Container(
                  height: 44, padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white12))),
                  child: const Row(children: [
                    Text('Chat LIVE', style: TextStyle(fontWeight: FontWeight.w800)),
                    Spacer(),
                    Text('Penonton —', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  ]),
                ),
                const Expanded(child: Center(child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.music_note, size: 35, color: Colors.white24),
                    SizedBox(height: 9),
                    Text('Chat TikTok akan tampil saat integrasi LIVE tersedia.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10)),
                  ]),
                ))),
              ]),
            )),
            const SizedBox(height: 9),
            SizedBox(width: double.infinity, height: 66,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE9004F),
                  disabledBackgroundColor: const Color(0xFF641B35),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: null,
                icon: const Icon(Icons.wifi_tethering, size: 25),
                label: const Text('GO LIVE', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              )),
          ])),
        ]),
      )),
    ])),
  );

  Widget _navItem(IconData icon, String label, bool selected, VoidCallback onTap) =>
    Padding(padding: const EdgeInsets.only(bottom: 4), child: Material(
      color: selected ? novaBlue.withValues(alpha: .24) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(height: 49, child: Row(children: [
          const SizedBox(width: 9),
          Icon(icon, size: 19, color: selected ? Colors.white : Colors.white70),
          const SizedBox(width: 8),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? Colors.white : Colors.white70))),
        ])),
      ),
    ));

  Widget _smallPill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: .65), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: novaBlue),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
    ]),
  );

  Widget _controlTile(IconData icon, String label, bool enabled, ValueChanged<bool>? onChanged) =>
    SizedBox(width: 62, child: InkWell(
      onTap: onChanged == null ? null : () => onChanged(!enabled),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 18, color: enabled ? novaBlue : Colors.white70),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 9), maxLines: 1),
        if (onChanged != null) Icon(enabled ? Icons.toggle_on : Icons.toggle_off,
          size: 17, color: enabled ? novaBlue : Colors.white38),
      ]),
    ));

  void _showSceneManager() {
    showModalBottomSheet<void>(
      context: context, backgroundColor: panel,
      builder: (ctx) => SafeArea(child: SizedBox(height: 260, child: Column(children: [
        const ListTile(title: Text('SCENE & SOURCES')),
        Expanded(child: ListView(children: [
          for (final s in scenes)
            ListTile(
              leading: Icon(scene == s ? Icons.radio_button_checked : Icons.layers, color: novaBlue),
              title: Text(s),
              subtitle: Text((sceneSources[s] ?? []).join(', ').isEmpty ? 'Belum ada sumber' : sceneSources[s]!.join(', ')),
              trailing: PopupMenuButton<String>(
                onSelected: (v) { Navigator.pop(ctx); if (v == 'rename') renameScene(s); if (v == 'delete') removeScene(s); },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'rename', child: Text('Ubah nama')),
                  if (scenes.length > 1) const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ]),
              onTap: () { setState(() => scene = s); Navigator.pop(ctx); },
            ),
        ])),
        Padding(padding: const EdgeInsets.all(8), child: Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(ctx); addScene(); },
            icon: const Icon(Icons.add), label: const Text('Tambah Scene'))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton.icon(onPressed: () { Navigator.pop(ctx); addSource(); },
            icon: const Icon(Icons.add_box), label: const Text('Tambah Source'))),
        ])),
      ]))),
    );
  }
}


class LiveCameraPreview extends StatefulWidget {
  const LiveCameraPreview({super.key, this.resolutionPreset = ResolutionPreset.high});
  final ResolutionPreset resolutionPreset;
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
      final next = CameraController(selected, widget.resolutionPreset, enableAudio: false);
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
