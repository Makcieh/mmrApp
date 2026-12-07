import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/connected_messages.dart';
import 'src/designs_screen.dart';
import 'src/home_screen.dart';
import 'src/messages_screen.dart';
import 'src/print_screen.dart';
import 'src/printing.dart';
import 'src/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (url.isEmpty != key.isEmpty) {
    throw StateError('Set both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.');
  }
  final supabase = url.isEmpty
      ? null
      : await Supabase.initialize(url: url, publishableKey: key, debug: false);
  runApp(MmrApp(messagingClient: supabase?.client));
}

class MmrApp extends StatelessWidget {
  const MmrApp({super.key, this.messagingClient});

  final SupabaseClient? messagingClient;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MMR Printing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: purple)
            .copyWith(primary: purple, onSurface: inkColor),
      ),
      home: _PrintingApp(messagingClient: messagingClient),
    );
  }
}

enum _Tab {
  home('Home', Icons.home_outlined),
  print('Print', Icons.view_in_ar_outlined),
  designs('Designs', Icons.folder_outlined),
  messages('Messages', Icons.chat_bubble_outline_rounded);

  const _Tab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _PrintingApp extends StatefulWidget {
  const _PrintingApp({required this.messagingClient});

  final SupabaseClient? messagingClient;

  @override
  State<_PrintingApp> createState() => _PrintingAppState();
}

class _PrintingAppState extends State<_PrintingApp> {
  final _messageDraft = TextEditingController();
  final _files = [PrintDesign.wave, PrintDesign.campus, PrintDesign.keycap];
  _Tab _tab = _Tab.home;
  _Tab _beforeMessages = _Tab.home;
  PrintService? _designFilter;
  PrintService _printService = PrintService.model;
  PrintDesign? _initialPrintDesign;
  int _printSession = 0;
  bool _isPicking = false;
  bool _openedMessages = false;

  @override
  void dispose() {
    _messageDraft.dispose();
    super.dispose();
  }

  void _selectTab(_Tab tab) {
    if (tab == _tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (tab == _Tab.messages) {
        _beforeMessages = _tab;
        _openedMessages = true;
      }
      _tab = tab;
    });
  }

  void _startPrint(PrintService service, {PrintDesign? design}) => setState(() {
    _printService = service;
    _initialPrintDesign = design;
    _printSession++;
    _tab = _Tab.print;
  });

  void _openMessages([String? draft]) {
    if (draft != null) {
      final existing = _messageDraft.text.trim();
      final text = existing.isEmpty ? draft : '$existing\n\n$draft';
      if (existing != draft) {
        _messageDraft.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    }
    _selectTab(_Tab.messages);
  }

  Future<PrintDesign?> _pickFile({
    PrintService? service,
    bool save = false,
  }) async {
    if (_isPicking) return null;
    _isPicking = true;
    try {
      final extensions = switch (service) {
        PrintService.model => const ['stl', '3mf'],
        PrintService.shirt => const ['png', 'pdf'],
        null => const ['stl', '3mf', 'png', 'pdf'],
      };
      final file = await openFile(
        acceptedTypeGroups: [
          XTypeGroup(
            label: 'Print designs',
            extensions: extensions,
            uniformTypeIdentifiers: service == PrintService.shirt
                ? const ['public.png', 'com.adobe.pdf']
                : const ['public.data'],
          ),
        ],
      );
      if (!mounted || file == null) return null;
      final dot = file.name.lastIndexOf('.');
      final extension = dot > 0
          ? file.name.substring(dot + 1).toLowerCase()
          : '';
      final fileService = PrintService.fromExtension(extension);
      if (fileService == null || !extensions.contains(extension)) {
        _showFileError(
          'Choose a ${extensions.map((value) => value.toUpperCase()).join(' or ')} file.',
        );
        return null;
      }
      final design = PrintDesign(
        name: file.name.substring(0, dot),
        format: extension.toUpperCase(),
        details: 'Added just now',
        service: fileService,
      );
      if (save) setState(() => _files.insert(0, design));
      return design;
    } on PlatformException {
      if (mounted) _showFileError('The file picker couldn’t open. Try again.');
      return null;
    } finally {
      _isPicking = false;
    }
  }

  void _showFileError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _addDesign() async {
    final design = await _pickFile(save: true);
    if (!mounted || design == null) return;
    if (_designFilter != null && _designFilter != design.service) {
      setState(() => _designFilter = design.service);
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: pageColor,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFFF0ECF5),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ColoredBox(
            color: pageColor,
            child: Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: IndexedStack(
                      index: _tab.index,
                      sizing: StackFit.expand,
                      children: [
                        HomeScreen(
                          onPrint: _startPrint,
                          onOrder: _openMessages,
                          onDesign: () => setState(() {
                            _designFilter = null;
                            _tab = _Tab.designs;
                          }),
                        ),
                        PrintScreen(
                          key: ValueKey(_printSession),
                          initialService: _printService,
                          initialDesign: _initialPrintDesign,
                          files: _files,
                          onClose: () => _selectTab(_Tab.home),
                          onMessage: _openMessages,
                          onPickFile: (service) =>
                              _pickFile(service: service, save: true),
                        ),
                        DesignsScreen(
                          files: _files,
                          filter: _designFilter,
                          onFilter: (filter) =>
                              setState(() => _designFilter = filter),
                          onAdd: _addDesign,
                          onUse: (design) =>
                              _startPrint(design.service, design: design),
                          onAsk: (design) => _openMessages(
                            'Hi! I’d like to ask about ${design.name}.',
                          ),
                        ),
                        if (widget.messagingClient case final client?)
                          if (_openedMessages)
                            ConnectedMessages(
                              client: client,
                              draft: _messageDraft,
                              onBack: () => _selectTab(_beforeMessages),
                            )
                          else
                            const SizedBox.shrink()
                        else
                          MessagesScreen(
                            controller: _messageDraft,
                            onBack: () => _selectTab(_beforeMessages),
                            onPickFile: _pickFile,
                          ),
                      ],
                    ),
                  ),
                ),
                _BottomNavigation(current: _tab, onSelect: _selectTab),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.current, required this.onSelect});

  final _Tab current;
  final ValueChanged<_Tab> onSelect;

  @override
  Widget build(BuildContext context) {
    const messages = _Tab.messages;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (current != messages) ...[
              Align(
                alignment: Alignment.centerRight,
                child: FloatingActionButton(
                  tooltip: messages.label,
                  onPressed: () => onSelect(messages),
                  shape: const CircleBorder(),
                  backgroundColor: lime,
                  foregroundColor: plum,
                  elevation: 6,
                  child: Icon(messages.icon, size: 25),
                ),
              ),
              const SizedBox(height: 8),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Material(
                color: Colors.white,
                elevation: 6,
                shadowColor: plum.withValues(alpha: .2),
                shape: const StadiumBorder(
                  side: BorderSide(color: borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      for (final tab in const [
                        _Tab.home,
                        _Tab.print,
                        _Tab.designs,
                      ])
                        Expanded(
                          child: _NavigationItem(
                            tab: tab,
                            selected: tab == current,
                            onTap: () => onSelect(tab),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? lavender : null,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Icon(tab.icon, color: purple, size: 20),
            ),
            const SizedBox(height: 3),
            Text(
              tab.label,
              textAlign: TextAlign.center,
              style: type(10, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}
