import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';

class PhoneCountryPickerSheet extends StatefulWidget {
  const PhoneCountryPickerSheet({
    super.key,
    required this.selectedCountry,
    required this.onCountrySelected,
  });

  final PhoneCountry selectedCountry;
  final ValueChanged<PhoneCountry> onCountrySelected;

  @override
  State<PhoneCountryPickerSheet> createState() =>
      _PhoneCountryPickerSheetState();
}

class _PhoneCountryPickerSheetState extends State<PhoneCountryPickerSheet> {
  final _searchController = TextEditingController();
  List<PhoneCountry> _countries = PhoneCountries.all;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterCountries);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterCountries);
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries() {
    final query = _searchController.text;
    setState(() {
      _countries =
          PhoneCountries.all
              .where((country) => country.matches(query))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // A tap outside the search puts the keyboard away (owner 2026-11-28).
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Spacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Room above Done, as the guides' sheet has (owner
              // 2026-12-02).
              Gap(Spacing.md.h),
              // Done as a pill, like the flow's round back button (owner
              // 2026-11-28).
              const BottomSheetHeader(title: ''),
              // Room between Done and the search (owner 2026-11-28).
              Gap(Spacing.sm.h),
              // The app's search, as the guides' (owner 2026-11-28).
              SearchFormField(
                controller: _searchController,
                hintText: AppLocalizations.of(context)!.auth_countrySearchHint,
              ),
            ],
          ),
        ),
        // And between the search and the list.
        Gap(Spacing.lg.h),
        Expanded(
          child:
              _countries.isEmpty
                  ? EmptyStateWidget(
                    icon: Icons.search_off,
                    title: AppLocalizations.of(context)!.auth_countryNoneTitle,
                    subtitle:
                        AppLocalizations.of(context)!.auth_countryNoneSubtitle,
                  )
                  // The country and its code a little larger (owner
                  // 2026-11-28): SelectionTile's own text, two points up.
                  : Builder(
                    builder: (context) {
                      final theme = Theme.of(context);
                      final text = theme.textTheme;
                      return Theme(
                        data: theme.copyWith(
                          textTheme: text.copyWith(
                            bodyMedium: text.bodyMedium?.copyWith(
                              fontSize: (text.bodyMedium?.fontSize ?? 14) + 2,
                            ),
                            bodySmall: text.bodySmall?.copyWith(
                              fontSize: (text.bodySmall?.fontSize ?? 12) + 2,
                            ),
                          ),
                        ),
                        child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: Spacing.lg.w),
                    itemCount: _countries.length,
                    separatorBuilder: (_, __) => Gap(Spacing.sm.h),
                    itemBuilder: (context, index) {
                      final country = _countries[index];
                      final selected =
                          country.isoCode == widget.selectedCountry.isoCode &&
                          country.dialCode == widget.selectedCountry.dialCode;

                      return SelectionTile(
                        title: '${country.flag} ${country.name}',
                        subtitle: '${country.dialCode} • ${country.isoCode}',
                        isSelected: selected,
                        onTap: () {
                          widget.onCountrySelected(country);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                      );
                    },
                  ),
        ),
      ],
      ),
    );
  }
}
