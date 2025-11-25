import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillpath/models/online_course.dart';

class OnlineCourseService {
  static const String _coursesKey = 'online_courses';
  static const String _progressKey = 'course_progress';
  static const String _quizzesKey = 'course_quizzes';

  static OnlineCourseService? _instance;
  OnlineCourseService._();

  static OnlineCourseService get instance {
    _instance ??= OnlineCourseService._();
    return _instance!;
  }

  List<OnlineCourse> _courses = [];
  List<CourseProgress> _progressList = [];
  List<CourseQuiz> _quizzes = [];
  bool _initialized = false;
  
  // Stream controllers for real-time updates
  final StreamController<OnlineCourse> _courseUpdateController = StreamController<OnlineCourse>.broadcast();

  Future<void> initialize() async {
    if (_initialized) return;
    
    // Force refresh - clear old data and recreate with new slide content
    await _clearStoredData();
    await _createSampleCourses();
    _initialized = true;
  }

  Future<void> _clearStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_coursesKey);
    await prefs.remove(_progressKey);
    await prefs.remove(_quizzesKey);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load courses
    final coursesJson = prefs.getString(_coursesKey);
    if (coursesJson != null) {
      final coursesList = jsonDecode(coursesJson) as List<dynamic>;
      _courses = coursesList
          .map((json) => OnlineCourse.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    
    // Load progress
    final progressJson = prefs.getString(_progressKey);
    if (progressJson != null) {
      final progressList = jsonDecode(progressJson) as List<dynamic>;
      _progressList = progressList
          .map((json) => CourseProgress.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    
    // Load quizzes
    final quizzesJson = prefs.getString(_quizzesKey);
    if (quizzesJson != null) {
      final quizzesList = jsonDecode(quizzesJson) as List<dynamic>;
      _quizzes = quizzesList
          .map((json) => CourseQuiz.fromJson(json as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save courses
    await prefs.setString(
      _coursesKey,
      jsonEncode(_courses.map((course) => course.toJson()).toList()),
    );
    
    // Save progress
    await prefs.setString(
      _progressKey,
      jsonEncode(_progressList.map((progress) => progress.toJson()).toList()),
    );
    
    // Save quizzes
    await prefs.setString(
      _quizzesKey,
      jsonEncode(_quizzes.map((quiz) => quiz.toJson()).toList()),
    );
  }

  Future<void> _createSampleCourses() async {
    _courses = [
      OnlineCourse(
        id: 'course_1',
        title: 'Solar Panel Installation Safety',
        description: 'Comprehensive safety training for solar panel installation, covering electrical hazards, fall protection, and equipment handling.',
        imageUrl: 'assets/images/OSHA_construction_safety_hard_hat_worker_null_1759582303513.jpg',
        estimatedMinutes: 45,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        modules: [
          CourseModule(
            id: 'mod_1_1',
            title: 'Introduction to Solar Safety',
            type: 'text',
            orderIndex: 0,
            estimatedDuration: 5,
            content: '''
            {
              "slides": [
                {
                  "headline": "Welcome to Solar Safety Training",
                  "image": "assets/images/safety_training_presentation_null_1760118831247.jpg",
                  "content": "Welcome to your comprehensive solar panel installation safety training! Working with solar energy systems is rewarding work that helps build a cleaner future, but it comes with unique challenges and risks that require your full attention and respect.\\n\\nIn the solar industry, we often say that every sunrise brings new opportunities—but also new responsibilities. As a solar installation professional, you'll be working at heights, handling electrical components, and managing heavy equipment, often in challenging weather conditions. This training will equip you with the knowledge and mindset needed to complete every job safely and successfully.",
                  "speakerNote": "Emphasize that solar work is both meaningful and inherently risky. Set a positive but serious tone about safety.",
                  "altText": "Professional solar installer in safety gear working on rooftop installation"
                },
                {
                  "headline": "Why Solar Safety Matters More Than Ever",
                  "image": "assets/images/solar_panels_safety_equipment_null_1760118827048.jpg",
                  "content": "The solar industry has experienced explosive growth, with installations increasing by over 20% annually. With this growth comes an urgent need for highly trained, safety-conscious professionals. Industry data shows that 85% of solar installation accidents could have been prevented with proper training and safety protocols.\\n\\nEvery accident not only causes human suffering but also sets back the entire industry's reputation and growth. When you prioritize safety, you're not just protecting yourself—you're helping to build trust in renewable energy and creating a sustainable career path for yourself and future solar professionals.",
                  "speakerNote": "Connect personal safety to industry success and environmental impact. Make safety feel like a professional responsibility, not just a personal one.",
                  "altText": "Chart showing solar industry growth alongside safety statistics"
                },
                {
                  "headline": "Your Safety Learning Journey",
                  "image": "assets/images/construction_worker_safety_helmet_null_1760118828025.jpg",
                  "content": "This course is designed as a progressive journey through four critical safety domains that every solar professional must master. Think of these as the four pillars that will support your entire career in solar energy.\\n\\nFirst, we'll explore electrical safety fundamentals—because solar panels generate power the moment light hits them. Then we'll master fall protection systems, since most of your work happens at dangerous heights. Next comes equipment handling and ladder safety, ensuring you can move heavy components without injury. Finally, we'll cover emergency response protocols that could save lives on any jobsite.",
                  "speakerNote": "Present the learning path as a professional development opportunity, not just a compliance requirement.",
                  "altText": "Professional contractor wearing safety helmet reviewing training materials"
                },
                {
                  "headline": "The Professional's Safety Mindset",
                  "image": "assets/images/personal_protective_equipment_PPE_null_1760118832826.jpg",
                  "content": "True safety professionals understand that safety isn't just about following rules—it's about developing a mindset that automatically identifies and manages risks. This means constantly asking yourself: 'What could go wrong here?' and 'How can I prevent it?'\\n\\nThe most successful solar installers are those who've learned to see safety as a competitive advantage. When customers see professionals who take safety seriously, they gain confidence in the entire project. When employers see workers who prioritize safety, they trust them with more complex and higher-paying assignments.",
                  "speakerNote": "Frame safety as a professional skill that leads to career advancement, not just injury prevention.",
                  "altText": "Collection of personal protective equipment laid out professionally"
                }
              ]
            }
            ''',
          ),
          CourseModule(
            id: 'mod_1_2',
            title: 'Electrical Safety Fundamentals',
            type: 'text',
            orderIndex: 1,
            estimatedDuration: 10,
            content: '''
            {
              "slides": [
                {
                  "headline": "The Hidden Danger: Solar Panels Are Always Live",
                  "image": "assets/images/electrical_safety_warning_null_1760118829013.png",
                  "content": "Here's what many people don't realize about solar panels: they start generating electricity the moment any light touches them—not just bright sunlight. Even on heavily overcast days, or under artificial lighting, solar panels are producing electrical current. There's no 'off switch' on a solar panel.\\n\\nThis fundamental reality changes everything about how we approach solar installation work. Unlike traditional electrical work where you can shut off the circuit breaker and work safely, solar panels require a completely different safety approach. You're essentially working with live electrical equipment from the moment you unpack the panels until they're properly isolated in the system.",
                  "speakerNote": "This is the most critical concept for new solar workers to understand. Emphasize that this makes solar work fundamentally different from other electrical work.",
                  "altText": "Warning symbols and electrical hazard indicators around solar panels"
                },
                {
                  "headline": "The Four Electrical Enemies You Must Respect",
                  "image": "assets/images/solar_panels_safety_equipment_null_1760118827048.jpg",
                  "content": "In solar installation, you face four primary electrical threats, and each one can be deadly. Electric shock occurs when you become part of the electrical circuit—even low voltage can be lethal under the right conditions. Arc flash creates an explosive release of energy that can cause severe burns and start fires instantly.\\n\\nElectrical fires can ignite materials and spread rapidly, especially on rooftops with limited escape routes. And electrocution—well, that's the ultimate consequence we're working to prevent. Understanding these hazards isn't meant to scare you, but to give you the healthy respect for electricity that will keep you safe throughout your career.",
                  "speakerNote": "Present these as serious but manageable risks. The goal is informed caution, not fear.",
                  "altText": "Split screen showing different types of electrical hazards in solar installation"
                },
                {
                  "headline": "Your Electrical Safety Arsenal",
                  "image": "assets/images/personal_protective_equipment_PPE_null_1760118832826.jpg",
                  "content": "Professional solar installers rely on a systematic approach to electrical safety that goes far beyond just wearing gloves. The foundation is de-energization—whenever possible, disconnect power sources before work begins. But remember, you can't de-energize solar panels themselves.\\n\\nLockout/Tagout (LOTO) procedures ensure that energy sources you can control stay controlled. Your personal protective equipment must be specifically rated for electrical work—regular work gloves won't protect you from electrical shock. And voltage testing isn't optional; it's your final verification that what you think is safe actually is safe.",
                  "speakerNote": "Present this as a professional toolkit, not just safety rules. Emphasize the testing step as the final safety check.",
                  "altText": "Professional electrical safety equipment laid out systematically"
                },
                {
                  "headline": "Gear Up Like Your Life Depends on It",
                  "image": "assets/images/construction_worker_safety_helmet_null_1760118828025.jpg",
                  "content": "Your electrical PPE is your last line of defense, and every piece must be specifically designed for electrical work. Safety glasses with side shields protect against arc flash and flying debris. Insulated gloves must be rated for the voltage levels you're working with—and they need to be inspected before every use.\\n\\nYour hard hat should be non-conductive and rated for electrical work. Flame-resistant clothing can mean the difference between minor burns and life-threatening injuries in an arc flash event. And insulated tools prevent you from accidentally creating a path to ground through your hands.",
                  "speakerNote": "Emphasize that this isn't general construction PPE—it must be specifically rated for electrical work. Quality matters when your safety depends on it.",
                  "altText": "Professional solar installer properly equipped with electrical-rated safety gear"
                }
              ]
            }
            ''',
          ),
          CourseModule(
            id: 'mod_1_3',
            title: 'Fall Protection Systems',
            type: 'text',
            orderIndex: 2,
            estimatedDuration: 8,
            content: '''
            {
              "slides": [
                {
                  "headline": "Heights Don't Give Second Chances",
                  "image": "assets/images/rooftop_construction_safety_null_1760118829879.jpg",
                  "content": "Let's talk about a sobering reality: a fall from just 10 feet can be fatal. In solar installation, you'll routinely work at heights of 20, 30, even 50 feet or more. At these heights, a fall isn't just dangerous—it's almost certainly catastrophic.\\n\\nWhat makes rooftop work particularly treacherous is that you're not just dealing with height. You're working on sloped surfaces, often in changing weather conditions, while handling heavy, awkward equipment. Your focus is divided between the technical work you're performing and maintaining your position and balance. This is exactly when accidents happen.",
                  "speakerNote": "Use concrete examples of fall distances to make the danger real. Don't rely on statistics alone—help them visualize the danger.",
                  "altText": "Solar installer working safely on steep residential rooftop with proper fall protection"
                },
                {
                  "headline": "Your Three Lines of Defense Against Falls",
                  "image": "assets/images/personal_protective_equipment_PPE_null_1760118832826.jpg",
                  "content": "Professional fall protection follows a hierarchy of three strategies, each with its own role in keeping you safe. Fall prevention systems like guardrails and safety nets create barriers that make falls physically impossible—these are your first choice whenever feasible.\\n\\nFall arrest systems, including personal fall arrest systems (PFAS), are designed to catch you if you do fall, limiting the distance and impact. Fall restraint systems are the middle ground—they prevent you from reaching areas where you could fall, essentially keeping you tethered to safety.",
                  "speakerNote": "Explain these as complementary strategies, not competing options. The best jobsites use multiple approaches.",
                  "altText": "Diagram showing the three types of fall protection systems in use on a rooftop"
                },
                {
                  "headline": "The Life-Supporting Trinity: Harness, Lanyard, Anchor",
                  "image": "assets/images/construction_worker_safety_helmet_null_1760118828025.jpg",
                  "content": "Your personal fall arrest system has three critical components, and each one must be perfect for the system to work. The full-body harness distributes the tremendous forces of a fall across your body—a belt or chest harness simply can't do this safely.\\n\\nThe connecting device, usually a shock-absorbing lanyard or self-retracting lifeline, controls the distance you fall and reduces the impact forces on your body. And the anchor point must be engineered to handle at least 5,000 pounds of force per person attached—that's not a suggestion, it's a life-or-death requirement.",
                  "speakerNote": "Emphasize that this is an integrated system where failure of any component means total system failure.",
                  "altText": "Close-up view of properly connected fall arrest system components"
                },
                {
                  "headline": "Harness Fitting: Your Daily Life Insurance Check",
                  "image": "assets/images/safety_training_presentation_null_1760118831247.jpg",
                  "content": "A harness that doesn't fit properly is worse than no harness at all—it gives you false confidence while potentially failing when you need it most. Every morning, putting on your harness should be like performing a life insurance check.\\n\\nStart with the leg straps snug but comfortable—they shouldn't cut off circulation, but they must be tight enough that you can't slip out. The chest strap should sit at mid-chest level, and the back D-ring must be centered between your shoulder blades. Take the time to adjust everything properly; your life literally depends on getting this right.",
                  "speakerNote": "Walk through the fitting process step by step. Consider having trainees practice this if equipment is available.",
                  "altText": "Step-by-step demonstration of proper harness fitting and adjustment"
                },
                {
                  "headline": "Inspection: The 30 Seconds That Could Save Your Life",
                  "image": "assets/images/rooftop_construction_safety_null_1760118829879.jpg",
                  "content": "Before you trust your life to any piece of fall protection equipment, you must inspect it thoroughly. Look for cuts, burns, chemical damage, or excessive wear on harness webbing. Check all hardware for cracks, distortion, or corrosion. Examine stitching for loose or broken threads.\\n\\nThis isn't busywork—it's the most important 30 seconds of your workday. Equipment that looks fine from a distance can have critical flaws that only close inspection will reveal. And remember, if you find any damage, no matter how minor it seems, that equipment is out of service immediately.",
                  "speakerNote": "Emphasize that inspection isn't optional and that any doubt means the equipment shouldn't be used. Better to lose a day of work than lose your life.",
                  "altText": "Hands performing detailed inspection of fall protection harness and hardware"
                }
              ]
            }
            ''',
          ),
          CourseModule(
            id: 'mod_1_4',
            title: 'Equipment Handling and Ladder Safety',
            type: 'text',
            orderIndex: 3,
            estimatedDuration: 10,
            content: '''
            {
              "slides": [
                {
                  "headline": "Solar Panels: Beautiful, Essential, and Surprisingly Heavy",
                  "image": "assets/images/solar_panels_safety_equipment_null_1760118827048.jpg",
                  "content": "A standard residential solar panel weighs between 40-50 pounds and measures about 3 feet by 5 feet. That might not sound like much, but when you're handling dozens of panels on a sloped roof, often in awkward positions, those numbers add up quickly. The size makes them unwieldy, and the smooth surface can be slippery.\\n\\nWhat makes panel handling particularly challenging is that they're valuable and fragile. You can't just grab them anywhere—you need to use proper lifting points to avoid damage. And unlike other construction materials, damaged solar panels often can't be repaired; they need to be completely replaced, which can cost thousands of dollars.",
                  "speakerNote": "Emphasize both the physical challenge and the financial responsibility of handling expensive equipment carefully.",
                  "altText": "Two workers properly lifting and carrying a solar panel using correct team lifting techniques"
                },
                {
                  "headline": "Team Lifting: Your Back Will Thank You Later",
                  "image": "assets/images/construction_worker_safety_helmet_null_1760118828025.jpg",
                  "content": "In solar installation, ego can be expensive—both in terms of back injuries and broken equipment. Solar panels should always be moved by two people minimum, even if you're strong enough to handle them alone. This isn't just about the weight; it's about control, stability, and having a backup if something goes wrong.\\n\\nWhen team lifting, communication is everything. Designate one person as the leader who calls out commands like 'lift,' 'move,' and 'down.' Clear your path before you start moving, and plan exactly where you're going before you pick up the panel. And remember: lift with your legs, keep your back straight, and keep the load close to your body.",
                  "speakerNote": "Stress that team lifting is about control and safety, not just strength. Good professionals always use proper technique.",
                  "altText": "Team of installers demonstrating proper lifting technique with clear communication"
                },
                {
                  "headline": "Ladder Safety: The Foundation of Rooftop Access",
                  "image": "assets/images/rooftop_construction_safety_null_1760118829879.jpg",
                  "content": "Your ladder is often your only way up to the work area and your only way down in an emergency. The 4:1 rule isn't just a guideline—it's physics. For every four feet of ladder height, the base needs to be one foot away from the wall. Get this wrong, and the ladder can slip out from under you or tip backward.\\n\\nThe three-point contact rule means you always have three points of contact with the ladder: either two hands and one foot, or two feet and one hand. This isn't always convenient when you're carrying tools, but it's non-negotiable. Tools should be hoisted up separately or carried in a tool belt that keeps your hands free.",
                  "speakerNote": "Use specific examples of what happens when these rules are broken. Physics doesn't forgive mistakes.",
                  "altText": "Properly positioned ladder showing 4:1 ratio with worker maintaining three-point contact"
                },
                {
                  "headline": "Weather: Your Silent Partner or Hidden Enemy",
                  "image": "assets/images/safety_training_presentation_null_1760118831247.jpg",
                  "content": "Weather conditions can turn routine equipment handling into dangerous situations faster than you might expect. Wind speeds above 25 mph make carrying large panels dangerous—they act like sails and can pull you off balance. Wet conditions make everything slippery, from ladder rungs to panel surfaces.\\n\\nHot weather creates its own hazards: equipment becomes too hot to touch safely, and worker fatigue increases dramatically. Cold weather makes materials brittle and reduces dexterity, making it harder to maintain secure grips. Learning to read conditions and know when to stop work isn't being overcautious—it's being professional.",
                  "speakerNote": "Help workers understand that weather assessment is part of professional judgment, not an excuse to avoid work.",
                  "altText": "Split screen showing safe vs unsafe weather conditions for solar installation work"
                },
                {
                  "headline": "Tool Safety: Every Tool Has Teeth",
                  "image": "assets/images/electrical_safety_warning_null_1760118829013.png",
                  "content": "Every tool in your arsenal has the potential to cause injury if used improperly or carelessly. Sharp tools should stay sharp—dull tools require more force and are more likely to slip. Power tools need GFCI protection, especially when working outdoors where moisture is always a concern.\\n\\nTool organization isn't just about efficiency; it's about safety. When tools are properly stored and secured, they can't fall and injure someone below. When everything has its place, you're not rushing to find what you need, which reduces the temptation to take shortcuts. And when tools are properly maintained, they work reliably when your safety depends on them.",
                  "speakerNote": "Connect tool safety to both personal injury prevention and professional efficiency. Good tool practices support both.",
                  "altText": "Organized tool setup showing proper storage, maintenance, and safety equipment"
                }
              ]
            }
            ''',
          ),
        ],
      ),
      OnlineCourse(
        id: 'course_2',
        title: 'OSHA 10-Hour Construction Safety',
        description: 'Essential OSHA construction safety training covering workplace hazards, personal protective equipment, and safety regulations.',
        imageUrl: 'assets/images/construction_hard_hat_safety_null_1759582432181.jpg',
        estimatedMinutes: 60,
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
        modules: [
          CourseModule(
            id: 'mod_2_1',
            title: 'OSHA Standards Overview',
            type: 'text',
            orderIndex: 0,
            estimatedDuration: 15,
            content: '''
            <h2>OSHA Standards Overview</h2>
            <p>The Occupational Safety and Health Administration (OSHA) sets and enforces safety standards to protect workers from workplace hazards.</p>
            
            <h3>OSHA's Mission:</h3>
            <p>To ensure safe and healthful working conditions by setting and enforcing standards and providing training, outreach, education, and assistance.</p>
            
            <h3>Key OSHA Rights:</h3>
            <ul>
              <li>Right to a safe workplace free from recognized hazards</li>
              <li>Right to receive safety training in a language you understand</li>
              <li>Right to request OSHA inspection if unsafe conditions exist</li>
              <li>Right to use personal protective equipment</li>
              <li>Right to access workplace injury and illness records</li>
            </ul>
            
            <h3>OSHA Inspection Process:</h3>
            <ol>
              <li>Opening conference with employer</li>
              <li>Workplace walkthrough inspection</li>
              <li>Closing conference to discuss findings</li>
              <li>Citation issuance if violations found</li>
            </ol>
            
            <div style="background-color: #f0f8ff; padding: 15px; border-left: 4px solid #184492; margin: 20px 0;">
              <strong>Remember:</strong> OSHA standards are minimum requirements. Employers can implement more stringent safety measures.
            </div>
            ''',
          ),
          CourseModule(
            id: 'mod_2_2',
            title: 'Hazard Recognition',
            type: 'text',
            orderIndex: 1,
            estimatedDuration: 20,
            content: '''
            <h2>Construction Hazard Recognition</h2>
            <p>Recognizing workplace hazards is the first step in preventing accidents and injuries.</p>
            
            <h3>The Fatal Four Construction Hazards:</h3>
            <ol>
              <li><strong>Falls:</strong> 36.5% of construction fatalities</li>
              <li><strong>Struck by Objects:</strong> 10.1% of construction fatalities</li>
              <li><strong>Electrocution:</strong> 8.5% of construction fatalities</li>
              <li><strong>Caught-in/Between:</strong> 7.3% of construction fatalities</li>
            </ol>
            
            <h3>Types of Hazards:</h3>
            <ul>
              <li><strong>Physical:</strong> Noise, vibration, temperature extremes</li>
              <li><strong>Chemical:</strong> Toxic substances, carcinogens</li>
              <li><strong>Biological:</strong> Bacteria, viruses, mold</li>
              <li><strong>Ergonomic:</strong> Repetitive motions, heavy lifting</li>
              <li><strong>Psychosocial:</strong> Workplace stress, violence</li>
            </ul>
            
            <h3>Hazard Assessment Steps:</h3>
            <ol>
              <li>Identify potential hazards</li>
              <li>Determine who might be harmed</li>
              <li>Evaluate risks and control measures</li>
              <li>Record findings and implement controls</li>
              <li>Review and update regularly</li>
            </ol>
            
            <div style="background-color: #fff3cd; padding: 15px; border-left: 4px solid #ffc107; margin: 20px 0;">
              <strong>Important:</strong> Report hazards immediately to your supervisor. Don't wait for someone else to notice or report them.
            </div>
            ''',
          ),
          CourseModule(
            id: 'mod_2_3',
            title: 'Personal Protective Equipment (PPE)',
            type: 'text',
            orderIndex: 2,
            estimatedDuration: 15,
            content: '''
            <h2>Personal Protective Equipment (PPE)</h2>
            <p>PPE is equipment designed to protect workers from serious workplace injuries or illnesses resulting from contact with hazards.</p>
            
            <h3>PPE Hierarchy of Controls:</h3>
            <p>PPE should be the last line of defense after other controls:</p>
            <ol>
              <li>Elimination/Substitution</li>
              <li>Engineering controls</li>
              <li>Administrative controls</li>
              <li>Personal protective equipment</li>
            </ol>
            
            <h3>Basic Construction PPE:</h3>
            <ul>
              <li><strong>Hard hats:</strong> Protect against falling objects and electrical hazards</li>
              <li><strong>Safety glasses:</strong> Protect eyes from particles and chemicals</li>
              <li><strong>High-visibility clothing:</strong> Increase visibility to equipment operators</li>
              <li><strong>Steel-toed boots:</strong> Protect feet from crushing and puncture hazards</li>
              <li><strong>Work gloves:</strong> Protect hands from cuts, burns, and chemical exposure</li>
            </ul>
            
            <h3>PPE Maintenance:</h3>
            <ul>
              <li>Inspect before each use</li>
              <li>Clean and maintain properly</li>
              <li>Replace damaged equipment immediately</li>
              <li>Store in designated areas</li>
              <li>Follow manufacturer guidelines</li>
            </ul>
            
            <div style="background-color: #d4edda; padding: 15px; border-left: 4px solid #28a745; margin: 20px 0;">
              <strong>Best Practice:</strong> PPE must fit properly to be effective. Ensure all equipment is properly sized and adjusted.
            </div>
            ''',
          ),
        ],
      ),
      OnlineCourse(
        id: 'course_3',
        title: 'Electrical Systems & Wiring',
        description: 'Professional training on electrical systems, wiring techniques, circuit analysis, and electrical code compliance for contractors.',
        imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?ixlib=rb-4.0.3&auto=format&fit=crop&w=2069&q=80',
        estimatedMinutes: 90,
        createdAt: DateTime.now().subtract(const Duration(days: 21)),
        modules: [
          CourseModule(
            id: 'mod_3_1',
            title: 'Electrical Fundamentals',
            type: 'text',
            orderIndex: 0,
            estimatedDuration: 20,
            content: '''
            <h2>Electrical Fundamentals</h2>
            <p>Understanding basic electrical principles is essential for safe and effective electrical work.</p>
            
            <h3>Basic Electrical Concepts:</h3>
            <ul>
              <li><strong>Voltage (V):</strong> Electrical pressure or potential difference</li>
              <li><strong>Current (A):</strong> Flow of electrical charge (amperes)</li>
              <li><strong>Resistance (Ω):</strong> Opposition to current flow (ohms)</li>
              <li><strong>Power (W):</strong> Rate of energy consumption (watts)</li>
            </ul>
            
            <h3>Ohm's Law:</h3>
            <p>The fundamental relationship between voltage, current, and resistance:</p>
            <ul>
              <li><strong>V = I × R</strong> (Voltage = Current × Resistance)</li>
              <li><strong>I = V ÷ R</strong> (Current = Voltage ÷ Resistance)</li>
              <li><strong>R = V ÷ I</strong> (Resistance = Voltage ÷ Current)</li>
            </ul>
            
            <h3>Types of Electrical Current:</h3>
            <ul>
              <li><strong>DC (Direct Current):</strong> Flows in one direction (batteries, solar panels)</li>
              <li><strong>AC (Alternating Current):</strong> Changes direction periodically (household power)</li>
            </ul>
            
            <h3>Circuit Types:</h3>
            <ul>
              <li><strong>Series:</strong> Components connected end-to-end in a single path</li>
              <li><strong>Parallel:</strong> Components connected across common points</li>
              <li><strong>Series-Parallel:</strong> Combination of both types</li>
            </ul>
            
            <div style="background-color: #f0f8ff; padding: 15px; border-left: 4px solid #184492; margin: 20px 0;">
              <strong>Key Point:</strong> Understanding these fundamentals is crucial for troubleshooting electrical problems and ensuring safe installations.
            </div>
            ''',
          ),
          CourseModule(
            id: 'mod_3_2',
            title: 'Wiring Methods and Materials',
            type: 'text',
            orderIndex: 1,
            estimatedDuration: 25,
            content: '''
            <h2>Wiring Methods and Materials</h2>
            <p>Proper wiring methods and materials are essential for safe, code-compliant electrical installations.</p>
            
            <h3>Common Wiring Methods:</h3>
            <ul>
              <li><strong>Romex (NM Cable):</strong> Non-metallic sheathed cable for residential use</li>
              <li><strong>Conduit Systems:</strong> Protective enclosures for wires</li>
              <li><strong>Armored Cable (AC/MC):</strong> Metal-clad cables for protection</li>
              <li><strong>Underground Feeder (UF):</strong> Direct burial applications</li>
            </ul>
            
            <h3>Conductor Materials:</h3>
            <ul>
              <li><strong>Copper:</strong> Most common, excellent conductivity</li>
              <li><strong>Aluminum:</strong> Lighter, requires special considerations</li>
              <li><strong>Copper-clad Aluminum:</strong> Combines benefits of both</li>
            </ul>
            
            <h3>Wire Sizing and Ampacity:</h3>
            <p>Wire size is determined by:</p>
            <ul>
              <li>Current carrying requirements (ampacity)</li>
              <li>Voltage drop considerations</li>
              <li>Installation conditions (temperature, bundling)</li>
              <li>Length of circuit run</li>
            </ul>
            
            <h3>Installation Best Practices:</h3>
            <ol>
              <li>Plan the route before pulling wire</li>
              <li>Use proper pulling techniques to avoid damage</li>
              <li>Maintain proper bend radii</li>
              <li>Support cables at required intervals</li>
              <li>Protect cables from physical damage</li>
              <li>Make secure, tight connections</li>
            </ol>
            
            <div style="background-color: #fff3cd; padding: 15px; border-left: 4px solid #ffc107; margin: 20px 0;">
              <strong>Important:</strong> Always consult the National Electrical Code (NEC) and local codes for specific requirements.
            </div>
            ''',
          ),
          CourseModule(
            id: 'mod_3_3',
            title: 'Circuit Analysis and Troubleshooting',
            type: 'text',
            orderIndex: 2,
            estimatedDuration: 25,
            content: '''
            <h2>Circuit Analysis and Troubleshooting</h2>
            <p>Effective troubleshooting requires systematic analysis and the right tools and techniques.</p>
            
            <h3>Essential Testing Equipment:</h3>
            <ul>
              <li><strong>Multimeter:</strong> Measures voltage, current, resistance</li>
              <li><strong>Non-contact voltage tester:</strong> Detects presence of voltage</li>
              <li><strong>Clamp meter:</strong> Measures current without breaking circuit</li>
              <li><strong>Insulation tester (Megger):</strong> Tests wire insulation integrity</li>
              <li><strong>Circuit tracer:</strong> Identifies specific circuits</li>
            </ul>
            
            <h3>Troubleshooting Process:</h3>
            <ol>
              <li><strong>Gather information:</strong> What symptoms are present?</li>
              <li><strong>Visual inspection:</strong> Look for obvious problems</li>
              <li><strong>Verify safety:</strong> Turn off power, test equipment</li>
              <li><strong>Systematic testing:</strong> Work from source to load</li>
              <li><strong>Isolate the problem:</strong> Narrow down the cause</li>
              <li><strong>Repair and test:</strong> Fix issue and verify operation</li>
            </ol>
            
            <h3>Common Circuit Problems:</h3>
            <ul>
              <li><strong>Open circuits:</strong> Broken connections, blown fuses</li>
              <li><strong>Short circuits:</strong> Unwanted low-resistance paths</li>
              <li><strong>Ground faults:</strong> Current flowing to ground</li>
              <li><strong>High resistance:</strong> Poor connections, corrosion</li>
              <li><strong>Overloading:</strong> More current than circuit can handle</li>
            </ul>
            
            <h3>Safety During Troubleshooting:</h3>
            <ul>
              <li>Always verify de-energization before working</li>
              <li>Use lockout/tagout procedures</li>
              <li>Test meters on known live circuit first</li>
              <li>Wear appropriate PPE</li>
              <li>Work with a buddy when possible</li>
            </ul>
            
            <div style="background-color: #f8d7da; padding: 15px; border-left: 4px solid #dc3545; margin: 20px 0;">
              <strong>Safety First:</strong> Never assume a circuit is dead. Always test before touching any conductors.
            </div>
            ''',
          ),
        ],
      ),
    ];

    // Create sample quizzes
    _quizzes = [
      CourseQuiz(
        courseId: 'course_1',
        passingScore: 70,
        timeLimit: 5,
        questions: [
          CourseQuizQuestion(
            id: 'q1_1',
            question: 'What is the minimum strength requirement for a fall protection anchor point?',
            options: ['3,000 lbs', '5,000 lbs', '7,000 lbs', '10,000 lbs'],
            correctAnswerIndex: 1,
            explanation: 'Fall protection anchor points must be capable of supporting at least 5,000 pounds per person attached, as required by OSHA standards.',
          ),
          CourseQuizQuestion(
            id: 'q1_2',
            question: 'When working with solar panels, what should you remember about their electrical output?',
            options: [
              'They only produce electricity in direct sunlight',
              'They produce electricity whenever light is present, even on cloudy days',
              'They are completely safe to handle during installation',
              'They only become energized after grid connection'
            ],
            correctAnswerIndex: 1,
            explanation: 'Solar panels generate electricity whenever exposed to light, including cloudy conditions. Always treat them as live electrical equipment.',
          ),
          CourseQuizQuestion(
            id: 'q1_3',
            question: 'What is the proper ladder setup ratio (4:1 rule)?',
            options: [
              'For every 4 feet of ladder height, the base should be 1 foot from the wall',
              'For every 1 foot of ladder height, the base should be 4 feet from the wall',
              'Use 4 people to hold the ladder for safety',
              'Check the ladder 4 times before each use'
            ],
            correctAnswerIndex: 0,
            explanation: 'The 4:1 rule states that for every 4 feet of ladder height, the base should be positioned 1 foot away from the wall for optimal stability.',
          ),
        ],
      ),
      CourseQuiz(
        courseId: 'course_2',
        passingScore: 70,
        timeLimit: 5,
        questions: [
          CourseQuizQuestion(
            id: 'q2_1',
            question: 'Which of the following is NOT one of the "Fatal Four" construction hazards?',
            options: ['Falls', 'Struck by Objects', 'Heat Exposure', 'Electrocution'],
            correctAnswerIndex: 2,
            explanation: 'The Fatal Four construction hazards are Falls, Struck by Objects, Electrocution, and Caught-in/Between. Heat exposure, while serious, is not part of the Fatal Four.',
          ),
          CourseQuizQuestion(
            id: 'q2_2',
            question: 'What percentage of construction fatalities are caused by falls?',
            options: ['25.5%', '30.2%', '36.5%', '42.1%'],
            correctAnswerIndex: 2,
            explanation: 'Falls account for 36.5% of construction fatalities, making them the leading cause of death in construction.',
          ),
          CourseQuizQuestion(
            id: 'q2_3',
            question: 'According to the PPE hierarchy of controls, when should PPE be used?',
            options: [
              'As the first line of defense',
              'Only during high-risk activities',
              'As the last line of defense after other controls',
              'Only when required by law'
            ],
            correctAnswerIndex: 2,
            explanation: 'PPE should be the last line of defense, used only after elimination/substitution, engineering controls, and administrative controls have been considered.',
          ),
        ],
      ),
      CourseQuiz(
        courseId: 'course_3',
        passingScore: 70,
        timeLimit: 5,
        questions: [
          CourseQuizQuestion(
            id: 'q3_1',
            question: 'According to Ohm\'s Law, if voltage increases and resistance stays the same, what happens to current?',
            options: ['Current decreases', 'Current increases', 'Current stays the same', 'Current becomes zero'],
            correctAnswerIndex: 1,
            explanation: 'According to Ohm\'s Law (I = V ÷ R), when voltage increases and resistance remains constant, current will increase proportionally.',
          ),
          CourseQuizQuestion(
            id: 'q3_2',
            question: 'What is the most common conductor material used in electrical wiring?',
            options: ['Aluminum', 'Copper', 'Silver', 'Gold'],
            correctAnswerIndex: 1,
            explanation: 'Copper is the most common conductor material due to its excellent conductivity, durability, and cost-effectiveness.',
          ),
          CourseQuizQuestion(
            id: 'q3_3',
            question: 'What is the first step in the electrical troubleshooting process?',
            options: ['Visual inspection', 'Gather information about symptoms', 'Test with multimeter', 'Turn off power'],
            correctAnswerIndex: 1,
            explanation: 'The first step in troubleshooting is to gather information about what symptoms are present. This helps guide the systematic approach to finding the problem.',
          ),
        ],
      ),
    ];

    await _saveData();
  }

  // Public methods
  List<OnlineCourse> getAllCourses() {
    return List.unmodifiable(_courses);
  }

  OnlineCourse? getCourse(String courseId) {
    return _courses.where((course) => course.id == courseId).firstOrNull;
  }

  CourseQuiz? getCourseQuiz(String courseId) {
    return _quizzes.where((quiz) => quiz.courseId == courseId).firstOrNull;
  }

  CourseProgress? getProgress(String courseId, String contractorId) {
    return _progressList
        .where((progress) => progress.courseId == courseId && progress.contractorId == contractorId)
        .firstOrNull;
  }

  Future<CourseProgress> startCourse(String courseId, String contractorId) async {
    final existingProgress = getProgress(courseId, contractorId);
    if (existingProgress != null) {
      return existingProgress;
    }

    final progress = CourseProgress(
      courseId: courseId,
      contractorId: contractorId,
      completedModules: [],
      startedAt: DateTime.now(),
      isCompleted: false,
    );

    _progressList.add(progress);
    await _saveData();
    return progress;
  }

  Future<void> completeModule(String courseId, String contractorId, String moduleId) async {
    final progressIndex = _progressList.indexWhere(
      (p) => p.courseId == courseId && p.contractorId == contractorId,
    );

    if (progressIndex == -1) return;

    final progress = _progressList[progressIndex];
    if (!progress.completedModules.contains(moduleId)) {
      final updatedModules = [...progress.completedModules, moduleId];
      final course = getCourse(courseId);
      
      final isCompleted = course != null && updatedModules.length >= course.modules.length;
      
      _progressList[progressIndex] = progress.copyWith(
        completedModules: updatedModules,
        isCompleted: isCompleted,
        completedAt: isCompleted ? DateTime.now() : null,
      );

      await _saveData();
    }
  }

  Future<void> completeQuiz(String courseId, String contractorId, Map<String, dynamic> results) async {
    final key = '${courseId}_${contractorId}_quiz';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, json.encode(results));
  }

  Future<Map<String, dynamic>?> getQuizResults(String courseId, String contractorId) async {
    try {
      final key = '${courseId}_${contractorId}_quiz';
      final prefs = await SharedPreferences.getInstance();
      final resultsJson = prefs.getString(key);
      if (resultsJson != null) {
        return json.decode(resultsJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  List<CourseProgress> getContractorProgress(String contractorId) {
    return _progressList
        .where((progress) => progress.contractorId == contractorId)
        .toList();
  }

  // New methods for real-time updates and compatibility
  Stream<OnlineCourse> getCourseUpdates(String courseId) {
    return _courseUpdateController.stream.where((course) => course.id == courseId);
  }

  Future<CourseProgress?> getUserProgress(String courseId, String contractorId) async {
    return getProgress(courseId, contractorId);
  }

  Future<void> markModuleComplete(String courseId, String moduleId, String contractorId) async {
    await completeModule(courseId, contractorId, moduleId);
  }

  Future<void> updateModuleContent(String courseId, String moduleId, String newContent) async {
    final courseIndex = _courses.indexWhere((c) => c.id == courseId);
    if (courseIndex == -1) return;

    final course = _courses[courseIndex];
    final moduleIndex = course.modules.indexWhere((m) => m.id == moduleId);
    if (moduleIndex == -1) return;

    final updatedModule = course.modules[moduleIndex].copyWith(content: newContent);
    final updatedModules = [...course.modules];
    updatedModules[moduleIndex] = updatedModule;
    
    final updatedCourse = course.copyWith(modules: updatedModules);
    _courses[courseIndex] = updatedCourse;
    
    await _saveData();
    _courseUpdateController.add(updatedCourse);
  }

  void dispose() {
    _courseUpdateController.close();
  }
}