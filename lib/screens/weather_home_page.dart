import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import '../models/weather_type.dart';
import '../services/weather_service.dart';
import '../widgets/weather_background.dart';

/// Home screen: no login, direct weather view with light/dark toggle and live API data.
class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  bool _isDarkMode = false;
  String _currentCity = 'Karachi';
  final WeatherService _weatherService = WeatherService();

  WeatherData? _weather;
  bool _loading = true;
  String? _error;
  /// Last city that loaded successfully; used to offer "Back to X" on error.
  String? _lastSuccessfulCity;

  @override
  void initState() {
    super.initState();
    _loadWeather(_currentCity);
  }

  Future<void> _loadWeather(String city) async {
    if (!mounted) return;
    setState(() {
      _currentCity = city;
      _loading = true;
      _error = null;
    });
    try {
      final data = await _weatherService.getCurrentWeather(city);
      if (!mounted) return;
      setState(() {
        _weather = data;
        _lastSuccessfulCity = city;
        _loading = false;
        _error = null;
      });
    } on WeatherServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong. Please try again.';
        _loading = false;
      });
    }
  }

  /// Background is always driven by real API data (or sunny fallback).
  WeatherType get _backgroundWeatherType =>
      _weather?.weatherType ?? WeatherType.sunny;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          WeatherBackground(
            weatherType: _backgroundWeatherType,
            isDarkMode: _isDarkMode,
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: _loading
                      ? _buildLoading()
                      : _error != null
                          ? _buildError()
                          : _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'weatherX',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
              letterSpacing: -0.5,
            ),
          ),
          _buildThemeToggle(),
        ],
      ),
    );
  }

  Widget _buildThemeToggle() {
    return Material(
      color: (_isDarkMode ? Colors.white : const Color(0xFF2D3748))
          .withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => setState(() => _isDarkMode = !_isDarkMode),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                size: 22,
                color: _isDarkMode ? Colors.amber.shade200 : Colors.amber.shade800,
              ),
              const SizedBox(width: 8),
              Text(
                _isDarkMode ? 'Dark' : 'Light',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                _isDarkMode ? Colors.white70 : const Color(0xFF2D3748),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Fetching weather for $_currentCity…',
            style: TextStyle(
              fontSize: 15,
              color: _isDarkMode ? Colors.white70 : const Color(0xFF4A5568),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    final hasPreviousCity = _lastSuccessfulCity != null &&
        _lastSuccessfulCity!.isNotEmpty &&
        _lastSuccessfulCity != _currentCity;
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: _isDarkMode ? Colors.amber.shade700 : Colors.amber.shade600,
      foregroundColor: _isDarkMode ? Colors.black87 : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    );
    final outlineStyle = OutlinedButton.styleFrom(
      foregroundColor: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
      side: BorderSide(
        color: (_isDarkMode ? Colors.white : const Color(0xFF2D3748))
            .withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: (_isDarkMode ? Colors.white70 : const Color(0xFF4A5568))
                  .withValues(alpha: 0.8),
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 24),
            if (hasPreviousCity) ...[
              FilledButton.icon(
                onPressed: () => _loadWeather(_lastSuccessfulCity!),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: Text('Back to $_lastSuccessfulCity'),
                style: buttonStyle,
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _openCitySearch,
              icon: const Icon(Icons.search_rounded, size: 20),
              label: const Text('Try another city'),
              style: outlineStyle,
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _loadWeather(_currentCity),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: TextButton.styleFrom(
                foregroundColor: _isDarkMode ? Colors.white70 : const Color(0xFF718096),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final w = _weather!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildLocationChip(w.cityName),
          const SizedBox(height: 32),
          _buildMainCard(w),
          const SizedBox(height: 24),
          _buildDetailsRow(w),
          const SizedBox(height: 20),
          _buildTipSection(w),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildTipSection(WeatherData w) {
    final fg = _isDarkMode ? Colors.white : const Color(0xFF2D3748);
    final muted = _isDarkMode ? Colors.white70 : const Color(0xFF718096);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_rounded,
            size: 24,
            color: Colors.amber.shade600,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tip',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  w.weatherTip,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openCitySearch() {
    final isDark = _isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF2D3748);
    final hintColor = isDark ? Colors.white54 : const Color(0xFF718096);
    final borderColor = (isDark ? Colors.white : const Color(0xFF2D3748)).withValues(alpha: 0.3);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: _CitySearchSheetContent(
          currentCity: _currentCity,
          textColor: textColor,
          hintColor: hintColor,
          borderColor: borderColor,
          isDark: isDark,
          onSearch: (city) {
            Navigator.of(context).pop();
            _loadWeather(city);
          },
        ),
      ),
    );
  }

  Widget _buildLocationChip(String cityName) {
    return Material(
      color: (_isDarkMode ? Colors.white : const Color(0xFF2D3748))
          .withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: _openCitySearch,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (_isDarkMode ? Colors.white : const Color(0xFF2D3748))
                  .withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 20,
                color: _isDarkMode ? Colors.white70 : const Color(0xFF4A5568),
              ),
              const SizedBox(width: 8),
              Text(
                cityName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.search_rounded,
                size: 18,
                color: _isDarkMode ? Colors.white70 : const Color(0xFF4A5568),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard(WeatherData w) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      decoration: BoxDecoration(
        color: (_isDarkMode ? Colors.white : Colors.white).withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: (_isDarkMode ? Colors.white : Colors.white).withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            w.weatherType.displayName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            w.tempFormatted,
            style: TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w200,
              color: _isDarkMode ? Colors.white : const Color(0xFF2D3748),
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            w.feelsLikeFormatted,
            style: TextStyle(
              fontSize: 15,
              color: (_isDarkMode ? Colors.white : const Color(0xFF4A5568))
                  .withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _capitalize(w.description),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: (_isDarkMode ? Colors.white70 : const Color(0xFF4A5568))
                  .withValues(alpha: 0.95),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsRow(WeatherData w) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDetailChip(Icons.water_drop_rounded, 'Humidity', w.humidityFormatted),
        const SizedBox(width: 20),
        _buildDetailChip(Icons.air_rounded, 'Wind', w.windFormatted),
      ],
    );
  }

  Widget _buildDetailChip(IconData icon, String label, String value) {
    final fg = _isDarkMode ? Colors.white : const Color(0xFF2D3748);
    final muted = _isDarkMode ? Colors.white70 : const Color(0xFF718096);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: muted),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: muted),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }
}

class _CitySearchSheetContent extends StatefulWidget {
  const _CitySearchSheetContent({
    required this.currentCity,
    required this.textColor,
    required this.hintColor,
    required this.borderColor,
    required this.isDark,
    required this.onSearch,
  });

  final String currentCity;
  final Color textColor;
  final Color hintColor;
  final Color borderColor;
  final bool isDark;
  final void Function(String city) onSearch;

  @override
  State<_CitySearchSheetContent> createState() => _CitySearchSheetContentState();
}

class _CitySearchSheetContentState extends State<_CitySearchSheetContent> {
  late final TextEditingController _controller;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentCity);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.currentCity.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final city = _controller.text.trim();
    if (city.isEmpty) return;
    setState(() => _searching = true);
    widget.onSearch(city);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Search city',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: widget.textColor,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          enabled: !_searching,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'e.g. Karachi, London, Tokyo',
            hintStyle: TextStyle(color: widget.hintColor),
            filled: true,
            fillColor: widget.textColor.withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: widget.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: widget.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: widget.isDark ? Colors.amber.shade400 : Colors.amber.shade700,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
          style: TextStyle(color: widget.textColor, fontSize: 16),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _searching ? null : _submit,
          icon: _searching
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(widget.textColor),
                  ),
                )
              : const Icon(Icons.search_rounded, size: 22),
          label: Text(_searching ? 'Searching…' : 'Get weather'),
          style: FilledButton.styleFrom(
            backgroundColor: widget.isDark ? Colors.amber.shade700 : Colors.amber.shade600,
            foregroundColor: widget.isDark ? Colors.black87 : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ],
    );
  }
}
