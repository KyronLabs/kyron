import '../l10n/app_localizations.dart';

// lib/screens/edit_profile_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:kyron_design_system/kyron_design_system.dart';

import '../models/country.dart';
import '../providers/current_user_provider.dart';
import '../providers/profile_provider.dart';
import '../services/profile_service.dart';
import '../utils/api_error_message.dart';
import '../utils/local_date.dart';
import '../widgets/action_sheet.dart';
import '../widgets/country_sheet.dart';
import '../widgets/images_field.dart';
import '../widgets/kyron_app_bar.dart';

/// Editing your own profile: the name, bio, country, website and the two
/// images. The "Edit profile" button used to lead nowhere.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _service = ProfileService();
  final _picker = ImagePicker();

  final _name = TextEditingController();
  final _bio = TextEditingController();
  final _website = TextEditingController();
  final _dob = TextEditingController();

  bool _prefilled = false;

  /// Picked from a list, so it is a code and not a controller.
  String? _country;

  /// The date of birth this session picked, if the account had none and the
  /// reader chose one. Null once saved or when one was already recorded: the
  /// field is left out of the save either way, because the backend locks it
  /// after the first recording and refuses anything sent afterwards.
  DateTime? _pickedDob;

  bool _saving = false;
  ImageSlot? _uploading;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _website.dispose();
    _dob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: KyronAppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => Navigator.pop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        ),
        title: Text(AppLocalizations.of(context).editProfile),
        actions: [
          TextButton(
            onPressed: _saving || !state.hasValue ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
      body: state.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, _) => _Failed(
          message: describeApiError(e, sessionIsLive: true),
          onRetry: () => ref.read(currentUserProvider.notifier).refresh(),
        ),
        data: (user) {
          // Prefill once. Doing it on every build would overwrite whatever is
          // being typed each time the provider emits.
          if (!_prefilled) {
            _prefilled = true;
            _name.text = user.name ?? '';
            _bio.text = user.bio ?? '';
            _country = Countries.isCode(user.country) ? user.country : null;
            _website.text = user.website ?? '';
            _dob.text = _formatIsoDob(user.dateOfBirth) ?? '';
          }

          return SafeArea(
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(SpacingTokens.space20),
                children: [
                  ImagesField(
                    avatarUrl: user.avatarUrl,
                    coverUrl: user.coverUrl,
                    uploading: _uploading,
                    onPickAvatar: () => _upload(ImageSlot.avatar),
                    onPickCover: () => _upload(ImageSlot.cover),
                  ),
                  const SizedBox(height: SpacingTokens.space24),
                  _field(
                    _name,
                    AppLocalizations.of(context)
                        .ui('profile_display_name', 'Display name'),
                    Iconsax.user_copy,
                    maxLength: 50,
                  ),
                  const SizedBox(height: SpacingTokens.space16),
                  _field(
                    _bio,
                    AppLocalizations.of(context).ui('profile_bio', 'Bio'),
                    Iconsax.note_text_copy,
                    maxLength: 300,
                    maxLines: 4,
                  ),
                  const SizedBox(height: SpacingTokens.space16),
                  CountryField(
                    code: _country,
                    onChanged: (code) => setState(() => _country = code),
                  ),
                  const SizedBox(height: SpacingTokens.space16),
                  _dobField(),
                  const SizedBox(height: SpacingTokens.space16),
                  _field(
                    _website,
                    AppLocalizations.of(context)
                        .ui('profile_website', 'Website'),
                    Iconsax.link_copy,
                    maxLength: 200,
                    keyboardType: TextInputType.url,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final uri = Uri.tryParse(
                        text.contains('://') ? text : 'https://$text',
                      );
                      return uri != null && uri.host.contains('.')
                          ? null
                          : 'That does not look like a web address';
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// An ISO date from the API, shown the reader's way. Null when it does not
  /// parse: a cached copy or a malformed value leaves the line empty rather
  /// than crashing the screen.
  String? _formatIsoDob(String? iso) {
    if (iso == null) return null;
    final date = DateTime.tryParse(iso);
    if (date == null) return null;
    return localDate(
      Localizations.localeOf(context).toString(),
      DateFormat.yMMMd,
      date,
    );
  }

  /// The date of birth. Editable once, through a picker: the backend records
  /// it the first time it is sent and locks it after that, so a date already
  /// on the account shows as settled instead of offering an edit that would
  /// only be refused.
  Widget _dobField() {
    final locked = _pickedDob == null && _dob.text.isNotEmpty;
    return TextFormField(
      controller: _dob,
      readOnly: true,
      onTap: locked ? null : _pickDob,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)
            .ui('profile_date_of_birth', 'Date of birth'),
        prefixIcon: const Icon(Iconsax.calendar_1_copy, size: 18),
        suffixIcon: locked ? const Icon(Iconsax.lock_1_copy, size: 18) : null,
        helperText: locked
            ? AppLocalizations.of(context).ui(
                'profile_date_of_birth_locked',
                'Recorded. This cannot be changed.',
              )
            : null,
      ),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickedDob ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pickedDob = picked;
      _dob.text = localDate(
        Localizations.localeOf(context).toString(),
        DateFormat.yMMMd,
        picked,
      );
    });
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    int? maxLength,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      // A multiline field is written from its top line down, so the icon
      // belongs beside that line. The decoration centres a prefix icon in the
      // whole box, which on the four-line Bio left it floating halfway down
      // the empty space, pointing at nothing.
      textAlignVertical: TextAlignVertical.top,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        prefixIcon: _prefix(context, icon, maxLines),
      ),
    );
  }

  /// The prefix icon, raised to the first line on a multiline field.
  ///
  /// There is no alignment knob for a prefix icon -- the decoration always
  /// centres it -- so the icon is given the lines below it as padding. A box
  /// of icon plus (maxLines - 1) lines, centred in a box of maxLines plus the
  /// content padding, puts the icon exactly on the first line, and stays there
  /// at any text scale because the padding is measured in the same lines the
  /// field is.
  Widget _prefix(BuildContext context, IconData icon, int maxLines) {
    const size = 18.0;
    if (maxLines <= 1) return Icon(icon, size: size);

    final style = Theme.of(context).textTheme.bodyLarge;
    final line = MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 16) *
        (style?.height ?? 1.2);

    return Padding(
      padding: EdgeInsets.only(bottom: (maxLines - 1) * line),
      child: Icon(icon, size: size),
    );
  }

  Future<void> _upload(ImageSlot slot) async {
    if (slot == ImageSlot.cover) {
      await _chooseCover();
      return;
    }
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
    );
    if (picked == null) return;

    setState(() => _uploading = slot);
    try {
      await _service.uploadAvatar(File(picked.path));
      // Re-read rather than patching locally: the URL comes from storage, and
      // guessing it is how a stale image ends up cached forever.
      ref.read(currentUserProvider.notifier).refresh();
      ref.read(profileProvider(null).notifier).load(force: true);
    } catch (e) {
      _report(describeApiError(e, sessionIsLive: true));
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  /// Where a cover comes from, asked the way Create your profile asks: a
  /// sheet with the gallery and one of Kyron's own. The cover tap used to go
  /// straight to the gallery, so the preset covers the profile screen
  /// advertises were unreachable once onboarding was over.
  Future<void> _chooseCover() async {
    final choice = await ActionSheet.show<_CoverSource>(
      context,
      title: AppLocalizations.of(context).literalcoverPhoto,
      actions: [
        SheetAction(
          value: _CoverSource.gallery,
          label: AppLocalizations.of(context).literalchooseFromGallery,
          icon: Iconsax.gallery_copy,
        ),
        SheetAction(
          value: _CoverSource.random,
          label: AppLocalizations.of(context).literaluseOneOfOurs,
          icon: Iconsax.shuffle_copy,
          detail: 'A picture from Kyron, if you have not got one in mind',
        ),
      ],
    );

    switch (choice) {
      case _CoverSource.gallery:
        await _uploadCoverFromGallery();
      case _CoverSource.random:
        await _useOurCover();
      case null:
        break;
    }
  }

  Future<void> _uploadCoverFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
    );
    if (picked == null) return;

    setState(() => _uploading = ImageSlot.cover);
    try {
      await _service.uploadCover(File(picked.path));
      ref.read(currentUserProvider.notifier).refresh();
      ref.read(profileProvider(null).notifier).load(force: true);
    } catch (e) {
      _report(describeApiError(e, sessionIsLive: true));
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  Future<void> _useOurCover() async {
    setState(() => _uploading = ImageSlot.cover);
    try {
      final url = await _service.randomCover();
      if (url == null) {
        // Storage holds no default covers, so there is nothing to pick.
        // Saying so beats a button that appears to do nothing.
        _report('No default covers are available yet.');
        return;
      }
      await _service.updateProfile(name: _name.text.trim(), coverUrl: url);
      ref.read(currentUserProvider.notifier).refresh();
      ref.read(profileProvider(null).notifier).load(force: true);
    } catch (e) {
      _report(describeApiError(e, sessionIsLive: true));
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  /// The picked date as the ISO day the API wants, built without intl: a
  /// DateFormat takes the app's locale, and languages with no intl date data
  /// would throw here before anything was sent.
  String _serializeDob(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await _service.updateProfile(
        name: _name.text.trim(),
        bio: _bio.text.trim(),
        country: (code: _country),
        website: _website.text.trim(),
        dateOfBirth: _pickedDob == null ? null : _serializeDob(_pickedDob!),
      );
      ref.read(currentUserProvider.notifier).refresh();
      ref.read(profileProvider(null).notifier).load(force: true);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileUpdated)),
      );
    } catch (e) {
      _report(describeApiError(e, sessionIsLive: true));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _report(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Where a cover comes from.
enum _CoverSource { gallery, random }

class _Failed extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _Failed({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SpacingTokens.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: SpacingTokens.space16),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
