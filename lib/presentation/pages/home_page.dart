import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart' as auth_event;
import '../blocs/profile/profile_bloc.dart';
import '../blocs/profile/profile_event.dart';
import '../blocs/profile/profile_state.dart';
import '../../domain/entities/user_profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const ProfileRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(const auth_event.LogoutRequested());
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProfileLoaded) {
            return _ProfileView(profile: state.profile);
          }
          if (state is ProfileFailure) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            context.read<AuthBloc>().add(const auth_event.LogoutRequested());
                          },
                          child: const Text('Login again'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final displayName = _joinName([
      profile.firstName,
      profile.lastName,
      profile.patronymic,
    ]);

    final primary = <MapEntry<String, String?>>[
      MapEntry('ID', profile.id),
      MapEntry('Username', profile.username),
      MapEntry('Phone', profile.phone),
      MapEntry('Email', profile.email),
    ];

    final details = <MapEntry<String, String?>>[
      MapEntry('Address', profile.addressLine),
      MapEntry('Birth date', profile.birthDate),
      MapEntry('Gender', profile.gender),
      MapEntry('Language', profile.language),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HeaderCard(
          name: displayName.isEmpty ? 'Unknown user' : displayName,
          username: profile.username,
          imageUrl: profile.imageUrl,
        ),
        const SizedBox(height: 12),
        _SectionCard(title: 'Contact', entries: primary),
        const SizedBox(height: 12),
        _SectionCard(title: 'Details', entries: details),
      ],
    );
  }

  String _joinName(List<String?> parts) {
    return parts.where((e) => e != null && e!.trim().isNotEmpty).map((e) => e!.trim()).join(' ');
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.name, required this.username, required this.imageUrl});

  final String name;
  final String? username;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: (imageUrl != null && imageUrl!.isNotEmpty)
                  ? NetworkImage(imageUrl!)
                  : null,
              child: (imageUrl == null || imageUrl!.isEmpty)
                  ? const Icon(Icons.person, size: 28)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (username != null && username!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('@$username', style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.entries});

  final String title;
  final List<MapEntry<String, String?>> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(entry.value ?? '-'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
