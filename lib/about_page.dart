import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final cardColor = isDarkMode ? Colors.grey[850] ?? Colors.black : Colors.white;
    final primaryTextColor = isDarkMode ? Colors.white : Colors.black;
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.grey[700];

    return Scaffold(
      appBar: AppBar(
        title: const Text('เกี่ยวกับแอปพลิเคชัน', style: TextStyle(color: Colors.white)),
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.blue[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'MySchedule',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'แอปพลิเคชันนี้ถูกพัฒนาขึ้นเพื่อเข้าร่วมการประกวดนวัตกรรม และในอนาคต หากได้รับการยอมรับและผ่านการประเมิน อาจมีการต่อยอดและเผยแพร่เพื่อใช้งานจริงอย่างเป็นทางการ',
                      style: theme.textTheme.bodyMedium?.copyWith(color: secondaryTextColor),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionCard(
              context,
              title: 'ข้อมูลผู้พัฒนา',
              icon: Icons.person,
              cardColor: cardColor,
              primaryTextColor: primaryTextColor,
              children: [
                _buildInfoRow(context, label: 'ชื่อ', value: 'นายอิทธิชัย แสงเงิน', icon: Icons.badge),
                _buildInfoRow(context, label: 'นักศึกษา', value: 'คณะศึกษาศาสตร์ ภาควิชาเทคโนโลยีดิจิทัล และนวัตกรรมการเรียนรู้ ชั้นปีที่ 3', icon: Icons.school),
                _buildInfoRow(context, label: 'โทรศัพท์', value: '0970023545', icon: Icons.phone),
                _buildInfoRow(context, label: 'อีเมล', value: '6604000668@rumail.ru.ac.th', icon: Icons.email),
                _buildInfoRow(context, label: 'ผู้พัฒนา', value: 'อิทธิชัย แสงเงิน', icon: Icons.code),
                _buildInfoRow(context, label: 'ผู้ออกแบบ', value: 'อิทธิชัย แสงเงิน', icon: Icons.brush),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionCard(
              context,
              title: 'แหล่งข้อมูล',
              icon: Icons.link,
              cardColor: cardColor,
              primaryTextColor: primaryTextColor,
              children: [
                _buildLinkRow(
                  context,
                  label: 'ลิงก์ข้อมูล',
                  url: 'https://drive.google.com/file/d/1ld0QiY3Kar8isk3-Y2jjYXX412pZpRjc/view?usp=sharing',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, {
    required String title,
    required IconData icon,
    required Color cardColor,
    required Color primaryTextColor,
    required List<Widget> children,
  }) {
    return Card(
      color: cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: primaryTextColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            ...children,
          ],
        ),
      ),
    );
  }

  // ปรับปรุง _buildInfoRow
  Widget _buildInfoRow(BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.grey[700];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: secondaryTextColor),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: secondaryTextColor,
                      fontSize: 14,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkRow(BuildContext context, {
    required String label,
    required String url,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final linkColor = isDarkMode ? Colors.blue[300] : Colors.blue[800];
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.grey[700];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.link, size: 20, color: secondaryTextColor),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () => _launchURL(url),
              child: Text(
                '$label: $url',
                style: TextStyle(
                  color: linkColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}