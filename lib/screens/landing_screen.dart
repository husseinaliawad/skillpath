import 'package:flutter/material.dart';
import 'package:skillpath/screens/login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section
              _buildHeader(context),

              // Hero Section
              _buildHeroSection(context),

              // Services Section
              _buildServicesSection(),

              // Features Section
              _buildFeaturesSection(),

              // Footer Section
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Row(
            children: [
              Padding(
                child: Image.asset(
                  'assets/images/SEC_logo.png',
                  height: 40,
                  fit: BoxFit.contain,
                  width: 150,
                ),
                padding: EdgeInsets.only(left: 10),
              ),
              _buildNavItem('الرئيسية', true),
              _buildNavItem('الخدمات', false),
              _buildNavItem('عن النظام', false),
              _buildNavItem('اتصل بنا', false),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  elevation: 0,
                ),
                child: const Text('تسجيل الدخول'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/registration'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[800],
                  side: BorderSide(color: Colors.blue[800]!),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('التسجيل'),
              ),
              const SizedBox(width: 24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title, bool isActive) {
    return Padding(
      padding: EdgeInsets.only(left: 32),
      child: Text(
        title,
        style: TextStyle(
          color: isActive ? Colors.blue[800] : Colors.grey[700],
          fontSize: 16,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(80.0),
      decoration: BoxDecoration(
        image: DecorationImage(
          colorFilter:
              ColorFilter.mode(Colors.black.withOpacity(0.6), BlendMode.darken),
          fit: BoxFit.cover,
          image: AssetImage('assets/images/Banner.jpg'),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue[600]!.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "نظام إدارة التدريب",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "نظام الشهادات الحرفية",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: Colors.white,
                shadows: [
                  Shadow(
                    offset: Offset(2, 2),
                    blurRadius: 4,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'منصة رقمية متطورة من الشركة السعودية للكهرباء لتأهيل وتدريب المقاولين\nوضمان حصولهم على الشهادات المهنية المعتمدة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                height: 1.6,
                shadows: [
                  Shadow(
                    offset: Offset(1, 1),
                    blurRadius: 2,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 8,
                  ),
                  child: const Text(
                    'ابدأ الآن ←',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 20),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    side: const BorderSide(color: Colors.white, width: 2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'تعرف على النظام',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
      color: Colors.grey[50],
      child: Column(
        children: [
          Text(
            'خدماتنا',
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'نقدم مجموعة شاملة من الخدمات لتطوير قدرات المقاولين',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 60),
          Row(
            children: [
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.school_outlined,
                  title: 'التدريب المهني',
                  description:
                      'برامج تدريبية متطورة تغطي جميع جوانب العمل في قطاع الكهرباء',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.quiz_outlined,
                  title: 'الاختبارات المعتمدة',
                  description: 'نظام تقييم شامل لقياس مستوى الكفاءة والمهارات',
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.workspace_premium_outlined,
                  title: 'الشهادات المهنية',
                  description:
                      'شهادات معتمدة تؤهل للعمل وفق أعلى المعايير المهنية',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String description,
    required MaterialColor color,
  }) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: color[700],
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue[600]!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.blue[300]!,
                width: 1.5,
              ),
            ),
            child: Text(
              '🏆 شهادات معتمدة',
              style: TextStyle(
                color: Colors.blue[800],
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'انواع الشهادات',
            style: TextStyle(
              color: Colors.blue[900],
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "شهادات معتمدة في المجالات الفنية",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.blue[800],
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 60),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: _ElectricalSafetyCertificate(),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: _TechnicalSkillsCertificate(),
              ),
              _ManagementSupervisionCertificate(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 32),
      color: Colors.grey[800],
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image(
                            image: AssetImage('assets/images/SEC_logo.png'),
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Saudi Electricity Company',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'شركة الكهرباء السعودية',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'نسعى لتطوير قطاع المقاولين وضمان حصولهم على أعلى مستويات التأهيل المهني',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 60),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'روابط مهمة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildFooterLink('الصفحة الرئيسية'),
                    _buildFooterLink('عن النظام'),
                    _buildFooterLink('الخدمات'),
                    _buildFooterLink('الأسئلة الشائعة'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تواصل معنا',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildContactInfo(Icons.email, 'info@se.gov.sa'),
                    _buildContactInfo(Icons.phone, '+966 11 234 5678'),
                    _buildContactInfo(
                        Icons.location_on, 'الرياض، المملكة العربية السعودية'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Container(
            height: 1,
            color: Colors.grey[700],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '© 2024 شركة الكهرباء السعودية. جميع الحقوق محفوظة.',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              Row(
                children: [
                  Text(
                    'سياسة الخصوصية',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'شروط الاستخدام',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[400],
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.grey[400],
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              softWrap: true,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ElectricalSafetyCertificate extends StatelessWidget {
  const _ElectricalSafetyCertificate();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/chelsea-WvusC5M-TM8-unsplash.jpg',
              height: 320,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 60),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.verified_user,
                  color: Colors.red[700],
                  size: 28,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "شهادة الطاقة الشمسية",
                style: TextStyle(
                  color: Color(0xFF1a1a1a),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "شهادة معتمدة تغطي معايير السلامة في انظمة الطاقة الشمسية و تؤهل المقاولين للعمل بأمان في تركيب وتشغيل الطاقة الشمسية",
                style: TextStyle(
                  color: Color(0xFF4a4a4a),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('تعرف أكثر'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TechnicalSkillsCertificate extends StatelessWidget {
  const _TechnicalSkillsCertificate();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.verified_user,
                  color: Colors.orange[700],
                  size: 28,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "شهادة التأهيل الفني",
                style: TextStyle(
                  color: Color(0xFF1a1a1a),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "دورات تدريبية متخصصة في التأهيل الفني وتطوير مهارات المقاولين وترتقي بخبراتهم وفق احدث المعايير و المتطلبات المهنية",
                style: TextStyle(
                  color: Color(0xFF4a4a4a),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('تعرف أكثر'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 60),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/-2.jpg',
              height: 320,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}

class _ManagementSupervisionCertificate extends StatelessWidget {
  const _ManagementSupervisionCertificate();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/cemrecan-yurtman-PYmZJakNyUk-unsplash.jpg',
              height: 320,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 60),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.verified_user,
                  color: Colors.green[700],
                  size: 28,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "دورات إلكترونية",
                style: TextStyle(
                  color: Color(0xFF1a1a1a),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "دورات الكترونيةمتقدمة في عدة مجالات وتنمي من مهارات المقاولين عبر تعلم تفاعلي ومرن",
                style: TextStyle(
                  color: Color(0xFF4a4a4a),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('تعرف أكثر'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

extension on LandingScreen {
  void _showSystemInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نبذة عن النظام'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'نظام إدارة التدريب والشهادات يوفر:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text('• دورات تدريبية متخصصة في جميع مجالات الكهرباء'),
            const Text('• اختبارات تقييمية معتمدة ومطورة بأحدث المعايير'),
            const Text('• شهادات مهنية معترف بها محلياً وإقليمياً'),
            const Text('• متابعة مستمرة لتطوير المهارات والكفاءات'),
            const Text('• دعم فني على مدار الساعة'),
            const SizedBox(height: 16),
            const Text(
              'ابدأ رحلتك المهنية اليوم من خلال التسجيل في النظام.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushNamed(context, '/registration');
            },
            child: const Text('التسجيل الآن'),
          ),
        ],
      ),
    );
  }
}
