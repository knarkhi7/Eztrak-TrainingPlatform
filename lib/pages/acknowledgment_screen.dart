import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'evaluation_submitted_screen.dart';

class AcknowledgmentScreen extends StatelessWidget {
  const AcknowledgmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= 600;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: lightBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: mainTextColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          'Acknowledgment',
          style: TextStyle(
            color: mainTextColor,
            fontSize: isTablet ? 20 : 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 24 : 16,
            8,
            isTablet ? 24 : 16,
            80,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderRow('Employee Name', 'John Smith'),
                const Divider(height: 1, color: Color(0xFFE5E5EA)),
                _buildHeaderRow('Evaluation Title', 'Valve Verification'),
                const SizedBox(height: 16),
                const Text(
                  'Statement',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: lightTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lorem ipsum dolor sit amet consectetur adipisicing elit. Vero facere iusto in, porro corrupti autem inventore eum quas molestiae reiciendis quibusdam aliquam aperiam nobis nemo ipsa animi sed, atque explicabo sint amet soluta rem eaque laboriosam. Veritatis rem officiis aliquam illum atque, hic corporis a quos, neque blanditiis totam laudantium. Repudiandae quod placeat quam minus distinctio nemo. Nemo facilis nostrum ratione ut, sunt molestias at perferendis sit fugit est neque suscipit nesciunt dicta ipsam qui quos fugiat autem, quae exercitationem. Atque explicabo eos amet fuga repellat earum voluptates! Quos nesciunt inventore, et necessitatibus provident natus error esse sed quae aliquid veniam.',
                  style: TextStyle(
                    fontSize: isTablet ? 13 : 12,
                    height: 1.35,
                    color: bodyTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Employee Signature',
                  style: TextStyle(
                    fontSize: 13,
                    color: lightTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 6),
                _buildSignatureBox(),
                const SizedBox(height: 16),
                const Text(
                  'Evaluator Signature',
                  style: TextStyle(
                    fontSize: 13,
                    color: lightTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 6),
                _buildSignatureBox(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 24 : 16,
            0,
            isTablet ? 24 : 16,
            16,
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E9B5C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EvaluationSubmittedScreen(),
                  ),
                );
              },
              child: Text(
                'Acknowledged',
                style: TextStyle(
                  fontSize: isTablet ? 16 : 15,
                  fontWeight: FontWeight.w600,
                  color: white,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: lightTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureBox() {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
    );
  }
}

