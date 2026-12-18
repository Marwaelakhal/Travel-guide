import "package:material_ui/material_ui.dart";

import "../data/egypt_data.dart";
import "../services/auth_service.dart";
import "../services/report_service.dart";
import "../theme.dart";
import "../utils/links.dart";

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _types = [
    ("💸", "Scam / overcharge"),
    ("🚑", "Accident"),
    ("👜", "Theft / lost item"),
  ];
  int _type = 0;
  final _desc = TextEditingController();
  String? _caseId;

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_desc.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please describe what happened")),
      );
      return;
    }
    // Backend decides where the report is stored (see report_service.dart).
    final report = await reports.send(
      userId: auth.currentUser.value?.id ?? "guest",
      type: _types[_type].$2,
      description: _desc.text,
    );
    if (mounted) setState(() => _caseId = report.id);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text("Need help?", style: serif(size: 30)),
          const Text(
            "Tourist Police: 126 · free, 24 hours",
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          Center(
            child: GestureDetector(
              onLongPress: () => callNumber(context, touristPoliceNumber),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Hold the SOS button to call")),
              ),
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.red.withValues(alpha: 0.25),
                      spreadRadius: 18,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  "SOS",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            "Hold to call the Tourist Police ($touristPoliceNumber)",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          const Text(
            "What happened?",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_types.length, (i) {
              final sel = i == _type;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                  child: InkWell(
                    onTap: () => setState(() => _type = i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.redSoft : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: sel ? AppColors.red : AppColors.border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _types[i].$1,
                            style: const TextStyle(fontSize: 26),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _types[i].$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: sel ? AppColors.red : AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "e.g. Taxi driver charged me 600 EGP and refused to use the meter.",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text(
              "Send report",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          if (_caseId != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Case #$_caseId",
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _Step(
                      "Report sent · auto-translated to Arabic",
                      true,
                    ),
                    const _Step("Received by Tourist Police", false),
                    const _Step("Officer on the way", false),
                    const _Step("Resolved", false),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String text;
  final bool done;
  const _Step(this.text, this.done);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(
          Icons.circle,
          size: 12,
          color: done ? Colors.green : AppColors.border,
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontWeight: done ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}
