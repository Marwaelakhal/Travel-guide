// FRONTEND 1 – the extra Home sections: weather, phrase of the day,
// recently viewed & saved, open now, one-day plans, festivals,
// currency converter and the safety banner.
import "dart:async";

import "package:material_ui/material_ui.dart";

import "../data/egypt_data.dart";
import "../data/home_content.dart";
import "../data/repository.dart";
import "../models/models.dart";
import "../services/auth_service.dart";
import "../services/live_service.dart";
import "../services/voice_service.dart";
import "../utils/arabic_match.dart";
import "../theme.dart";
import "../utils/links.dart";
import "../utils/opening_hours.dart";
import "../widgets/common.dart";
import "../widgets/figma.dart";
import "place_details_screen.dart";

void _open(BuildContext context, Place p) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: p)),
);

/// Section heading in the Figma serif style.
class HomeTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const HomeTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Row(
      children: [
        Expanded(child: Text(text, style: serif(size: 22))),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: Text(action!),
          ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ weather
/// Live weather for a city; tap to switch city.
class WeatherPill extends StatefulWidget {
  const WeatherPill({super.key});
  @override
  State<WeatherPill> createState() => _WeatherPillState();
}

class _WeatherPillState extends State<WeatherPill> {
  City _city = City.cairo;
  late Future<Weather?> _weather = live.weather(_city);

  void _next() => setState(() {
    _city = City.values[(_city.index + 1) % City.values.length];
    _weather = live.weather(_city);
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: "Weather in ${_city.label}. Tap to change city.",
    child: InkWell(
      onTap: _next,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(20),
        ),
        child: FutureBuilder<Weather?>(
          future: _weather,
          builder: (_, snap) {
            final w = snap.data;
            final text = snap.connectionState != ConnectionState.done
                ? "${_city.label} …"
                : w == null
                ? "${_city.label} · weather offline"
                : "${_city.label} ${w.tempC.round()}° · ${w.label}";
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wb_sunny_outlined,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

// ------------------------------------------------------------------ phrase
/// Arabic phrase coach: listen to the word, say it, get checked,
/// then move to the next word. Made for tourists who can't read Arabic.
class PhraseCard extends StatefulWidget {
  const PhraseCard({super.key});
  @override
  State<PhraseCard> createState() => _PhraseCardState();
}

enum _Coach { idle, speaking, listening, right, wrong, noMic, noVoice }

class _PhraseCardState extends State<PhraseCard> {
  late int _index = phrases.indexOf(phraseOfTheDay(DateTime.now()));
  _Coach _state = _Coach.idle;
  String _heard = "";

  Phrase get _p => phrases[_index];

  Future<void> _listen() async {
    setState(() => _state = _Coach.speaking);
    final spoke = await voice.speak(_p.arabic);
    if (mounted) setState(() => _state = spoke ? _Coach.idle : _Coach.noVoice);
  }

  Future<void> _sayIt() async {
    setState(() {
      _state = _Coach.listening;
      _heard = "";
    });
    final said = await voice.listen();
    if (!mounted) return;
    setState(() {
      if (said == null) {
        _state = _Coach.noMic;
      } else {
        _heard = said;
        _state = saidCorrectly(said, _p.arabic) ? _Coach.right : _Coach.wrong;
        if (_state == _Coach.right) learnedPhrases.add(_index);
      }
    });
  }

  void _next() => setState(() {
    _index = nextPhraseIndex(_index);
    _state = _Coach.idle;
    _heard = "";
  });

  String get _message => switch (_state) {
    _Coach.idle => "Tap Listen, then Say it.",
    _Coach.speaking => "Listen carefully…",
    _Coach.listening => "I'm listening – say \"${_p.sayIt}\"",
    _Coach.right => "Excellent! You said it right. 🎉",
    _Coach.wrong =>
      _heard.isEmpty
          ? "I didn't hear anything. Try again, a bit louder."
          : "Almost! I heard \"$_heard\". Listen again and try once more.",
    _Coach.noMic => "The microphone isn't available. Allow it in your settings to be checked.",
    _Coach.noVoice =>
      "This device has no Arabic voice yet. Say it like this: \"${_p.sayIt}\". "
          "To hear it, add Arabic speech in your phone or computer settings.",
  };

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF8A5A00);
    final busy = _state == _Coach.speaking || _state == _Coach.listening;
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.translate, color: brown),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SAY IT IN ARABIC · ${learnedPhrases.length}/${phrases.length} LEARNED",
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: brown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text("${_p.sayIt} – ${_p.meaning}", style: serif(size: 18)),
                  ],
                ),
              ),
              Text(
                _p.arabic,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : _listen,
                  icon: const Icon(Icons.volume_up),
                  label: const Text("Listen"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brown,
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : _sayIt,
                  icon: Icon(
                    _state == _Coach.listening ? Icons.hearing : Icons.mic,
                  ),
                  label: const Text("Say it"),
                  style: FilledButton.styleFrom(
                    backgroundColor: brown,
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _message,
            key: const Key("coachMessage"),
            style: TextStyle(
              height: 1.4,
              fontWeight: _state == _Coach.right
                  ? FontWeight.w700
                  : FontWeight.w400,
              color: _state == _Coach.right
                  ? const Color(0xFF1E6B3A)
                  : AppColors.ink,
            ),
          ),
          if (_state == _Coach.right ||
              _state == _Coach.wrong ||
              _state == _Coach.noMic)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _next,
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  _state == _Coach.right ? "Next word" : "Skip to next word",
                ),
                style: TextButton.styleFrom(foregroundColor: brown),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ my places
/// "Recently viewed" and "Saved places" rows (hidden while empty).
class MyPlacesSection extends StatelessWidget {
  const MyPlacesSection({super.key});

  Future<(List<Place>, List<Place>)> _load() async {
    final id = auth.currentUser.value?.id ?? "guest";
    final recent = await repo.recentlyViewed(id);
    final favIds = await repo.getFavorites(id);
    final all = await repo.getPlaces();
    return (recent, all.where((p) => favIds.contains(p.id)).toList());
  }

  Widget _row(BuildContext context, String title, List<Place> places) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeTitle(title),
      SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: places.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (_, i) => InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _open(context, places[i]),
            child: SizedBox(
              width: 200,
              child: Row(
                children: [
                  PlacePhoto(places[i], width: 80, height: 80),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          places[i].name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          places[i].city.label,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: repo.changes,
    builder: (_, _, _) => FutureBuilder<(List<Place>, List<Place>)>(
      future: _load(),
      builder: (_, snap) {
        final d = snap.data;
        if (d == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (d.$1.isNotEmpty) _row(context, "Recently viewed", d.$1),
            if (d.$2.isNotEmpty) _row(context, "Saved places", d.$2),
          ],
        );
      },
    ),
  );
}

// ------------------------------------------------------------------ open now
class OpenNowSection extends StatelessWidget {
  final List<Place> places;
  const OpenNowSection({super.key, required this.places});

  @override
  Widget build(BuildContext context) {
    final now = egyptNow();
    final open = places
        .where((p) => isOpenAt(p.openingHours, now) == true)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeTitle("Open now"),
        if (open.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              "Nothing with known hours is open right now "
              "(Egypt time ${now.hour.toString().padLeft(2, "0")}:${now.minute.toString().padLeft(2, "0")}). "
              "Most sites open early in the morning.",
              style: const TextStyle(height: 1.5),
            ),
          )
        else
          for (final p in open)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: PlacePhoto(p, width: 48, height: 48, radius: 10),
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(p.openingHours!.split("\n").first),
                  trailing: const Pill(
                    "Open",
                    color: Color(0xFFDDF3E4),
                    textColor: Color(0xFF1E6B3A),
                  ),
                  onTap: () => _open(context, p),
                ),
              ),
            ),
      ],
    );
  }
}

// ------------------------------------------------------------------ day plans
const _planPhotos = {
  "pyramids": Photos.pyramidsDusk,
  "muizz": Photos.muizzNight,
  "karnak": Photos.luxorNight,
  "felucca": Photos.feluccas,
};

class DayPlansSection extends StatelessWidget {
  final List<Place> places;
  const DayPlansSection({super.key, required this.places});

  void _show(BuildContext context, DayPlan plan) {
    final byId = {for (final p in places) p.id: p};
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plan.title, style: serif(size: 24)),
              Text(plan.city, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 12),
              for (final s in plan.stops)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 52,
                    child: Text(
                      s.time,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  title: Text(s.text),
                  trailing: byId[s.placeId] == null
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: byId[s.placeId] == null
                      ? null
                      : () {
                          Navigator.pop(sheet);
                          _open(context, byId[s.placeId]!);
                        },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const HomeTitle("Plan your day"),
      SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: dayPlans.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final plan = dayPlans[i];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _show(context, plan),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NetPhoto(_planPhotos[plan.photoKey]!.url),
                      const DecoratedBox(
                        decoration: BoxDecoration(color: Color(0x66000000)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              plan.title,
                              style: serif(size: 18, color: Colors.white),
                            ),
                            Text(
                              "${plan.city} · ${plan.stops.length} stops",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

// ------------------------------------------------------------------ festivals
class FestivalsSection extends StatelessWidget {
  const FestivalsSection({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const HomeTitle("Festivals and events"),
      for (final f in festivals)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.celebration_outlined, color: AppColors.ink),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.name, style: serif(size: 17)),
                        Text(
                          "${f.when} · ${f.where}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(f.about, style: const TextStyle(height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

// ------------------------------------------------------------------ currency
class CurrencyCard extends StatefulWidget {
  const CurrencyCard({super.key});
  @override
  State<CurrencyCard> createState() => _CurrencyCardState();
}

class _CurrencyCardState extends State<CurrencyCard> {
  final _amount = TextEditingController(text: "600");
  late final Future<Rates?> _rates = live.rates();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const HomeTitle("Currency converter"),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.mintLight,
          borderRadius: BorderRadius.circular(18),
        ),
        child: FutureBuilder<Rates?>(
          future: _rates,
          builder: (_, snap) {
            final r = snap.data;
            if (snap.connectionState != ConnectionState.done) {
              return const Text("Loading today's rates…");
            }
            if (r == null) {
              return const Text(
                "Rates need an internet connection. Try again later.",
              );
            }
            final egp = double.tryParse(_amount.text.replaceAll(",", "")) ?? 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key("egpAmount"),
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: "Amount in Egyptian pounds (EGP)",
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _value("US dollars", r.fromEgp(egp, "USD"), "\$"),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _value("Euros", r.fromEgp(egp, "EUR"), "€"),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "1 USD = ${r.egpPerUsd.toStringAsFixed(2)} EGP · live rate from open.er-api.com",
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _value(String label, double v, String sign) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        Text("$sign${v.toStringAsFixed(2)}", style: serif(size: 20)),
      ],
    ),
  );
}

// ------------------------------------------------------------------ safety
class SafetyBanner extends StatefulWidget {
  const SafetyBanner({super.key});
  @override
  State<SafetyBanner> createState() => _SafetyBannerState();
}

class _SafetyBannerState extends State<SafetyBanner> {
  int _tip = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (mounted) setState(() => _tip = (_tip + 1) % safetyTips.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 22),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.redSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.health_and_safety_outlined,
          color: AppColors.red,
          size: 30,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Travel safely", style: serif(size: 17)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  safetyTips[_tip],
                  key: ValueKey(_tip),
                  style: const TextStyle(height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => callNumber(context, touristPoliceNumber),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.red,
            minimumSize: const Size(64, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Text("126"),
        ),
      ],
    ),
  );
}
