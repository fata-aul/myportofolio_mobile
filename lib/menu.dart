import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/project_form.dart';
import 'package:myportofolio_mobile/screens/academic_list_page.dart';
import 'package:myportofolio_mobile/screens/education_form_page.dart';
import 'package:myportofolio_mobile/screens/project_list_page.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const String npm = '2506540853';
  static const String nama = 'Fata Akhmad';
  static const String kelas = 'PBP F';

  static const List<ItemHomepage> items = [
    ItemHomepage(
      'Lihat Proyek',
      Icons.folder,
      Colors.blue,
      pageBuilder: ProjectListPage.new,
    ),
    ItemHomepage(
      'Tambah Proyek',
      Icons.add_circle,
      Colors.teal,
      pageBuilder: ProjectFormPage.new,
      requiresLogin: true,
    ),
    ItemHomepage(
      'Lihat Edukasi',
      Icons.school,
      Colors.indigo,
      pageBuilder: AcademicListPage.new,
    ),
    ItemHomepage(
      'Tambah Edukasi',
      Icons.post_add,
      Colors.orange,
      pageBuilder: EducationFormPage.new,
      requiresLogin: true,
    ),
    ItemHomepage('Logout', Icons.logout, Colors.red, isLogout: true),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MyPortfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      drawer: const LeftDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Expanded(
                  child: InfoCard(title: 'NPM', content: npm),
                ),
                Expanded(
                  child: InfoCard(title: 'Name', content: nama),
                ),
                Expanded(
                  child: InfoCard(title: 'Class', content: kelas),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Selamat datang di MyPortfolio Mobile!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 16),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: items.map((item) => ItemCard(item: item)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(content, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class ItemHomepage {
  const ItemHomepage(
    this.name,
    this.icon,
    this.color, {
    this.pageBuilder,
    this.requiresLogin = false,
    this.isLogout = false,
  });

  final String name;
  final IconData icon;
  final Color color;
  final Widget Function()? pageBuilder;
  final bool requiresLogin;
  final bool isLogout;
}

class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item});

  final ItemHomepage item;

  Future<void> _onTap(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final authState = context.read<AuthState>();

    if (item.isLogout) {
      final wasLoggedIn = authState.isLoggedIn;
      await authState.logout();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasLoggedIn
                  ? 'You have been logged out.'
                  : 'You are not logged in.',
            ),
          ),
        );
      return;
    }

    if (item.requiresLogin) {
      final loggedIn = await ensureLoggedIn(context);
      if (!loggedIn) return;
    }

    final pageBuilder = item.pageBuilder;
    if (pageBuilder != null) {
      navigator.push(MaterialPageRoute(builder: (_) => pageBuilder()));
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Kamu telah menekan tombol ${item.name}!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _onTap(context),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
