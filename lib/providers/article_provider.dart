import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Article Model ─────────────────────────────────────────────────────────────

class Article {
  final String id;
  final String title;
  final String imageAsset;
  final String summary;
  final String content;
  final String author;
  final String readTime;
  final String category;

  const Article({
    required this.id,
    required this.title,
    required this.imageAsset,
    required this.summary,
    required this.content,
    required this.author,
    required this.readTime,
    required this.category,
  });
}

// ── Static article list ───────────────────────────────────────────────────────

final kArticles = [
  const Article(
    id: 'a1',
    title: 'The Impact of COVID-19 on Healthcare Systems',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'How the pandemic reshaped hospitals, telemedicine, and global health policy.',
    author: 'Dr. Sana Iqbal',
    readTime: '5 min read',
    category: 'Public Health',
    content:
        'The COVID-19 pandemic exposed critical vulnerabilities in healthcare systems worldwide. '
        'Hospitals faced unprecedented pressure as patient loads surged far beyond normal capacity. '
        'ICU beds were overwhelmed, healthcare workers faced burnout, and routine procedures were '
        'postponed indefinitely.\n\n'
        'One silver lining was the explosive growth of telemedicine. What would have taken years of '
        'regulatory change happened in weeks — patients began consulting doctors via video call, '
        'reducing infection risk and improving access for those in remote areas.\n\n'
        'Mental health services also saw dramatic demand increases. Isolation, grief, and economic '
        'stress drove a wave of anxiety and depression cases that systems were not prepared for.\n\n'
        'The pandemic also accelerated vaccine development timelines, proving that with proper funding '
        'and global collaboration, medical science can achieve breakthroughs at unprecedented speed.\n\n'
        'Looking forward, health systems that invest in digital infrastructure, pandemic preparedness '
        'reserves, and mental health capacity will be far better positioned for the next crisis.',
  ),
  const Article(
    id: 'a2',
    title: '10 Foods That Naturally Lower Blood Pressure',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'Simple dietary changes that can make a real difference for your heart health.',
    author: 'Dr. Asma Riaz',
    readTime: '4 min read',
    category: 'Nutrition',
    content:
        'High blood pressure (hypertension) affects over 1 billion people globally and is a leading '
        'cause of heart disease and stroke. The good news: diet can have a profound impact.\n\n'
        '1. Leafy greens like spinach and kale are rich in potassium, which helps kidneys flush out '
        'sodium and ease pressure on blood vessel walls.\n\n'
        '2. Berries contain flavonoids that relax blood vessels and improve their flexibility.\n\n'
        '3. Oats are high in soluble fiber which reduces LDL cholesterol and supports healthy BP.\n\n'
        '4. Bananas — a single medium banana provides about 422mg of potassium.\n\n'
        '5. Beetroot contains inorganic nitrates that convert to nitric oxide in the body, a '
        'powerful blood vessel relaxant.\n\n'
        '6. Garlic reduces arterial stiffness and has natural ACE-inhibiting properties.\n\n'
        '7. Lentils and legumes support kidney function and reduce inflammation.\n\n'
        '8. Dark chocolate (70%+ cocoa) contains flavanols that widen blood vessels.\n\n'
        '9. Olive oil contains oleic acid and antioxidants that protect against vascular damage.\n\n'
        '10. Pomegranate juice has been shown in studies to reduce systolic BP by up to 5%.\n\n'
        'Always consult your doctor before making major dietary changes, especially if you are on '
        'hypertension medication.',
  ),
  const Article(
    id: 'a3',
    title: 'Why Sleep Is the Most Underrated Health Habit',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'Science shows that sleep affects everything from immunity to memory consolidation.',
    author: 'Dr. Tariq Hassan',
    readTime: '6 min read',
    category: 'Mental Health',
    content:
        'We spend roughly one-third of our lives asleep, yet most people treat sleep as the first '
        'thing to sacrifice when life gets busy. This is one of the most costly health mistakes '
        'modern people make.\n\n'
        'During sleep, your brain clears toxic proteins including amyloid beta — a key player in '
        'Alzheimer\'s disease. Sleep is when memories are consolidated and learning is locked in. '
        'Students who sleep after studying retain up to 40% more information.\n\n'
        'Your immune system releases cytokines during sleep that fight infection and inflammation. '
        'People who sleep fewer than 7 hours are nearly 3x more likely to catch a cold when '
        'exposed to the virus.\n\n'
        'Hormonal balance depends critically on sleep. Growth hormone is almost entirely secreted '
        'during deep sleep. Cortisol, ghrelin, and leptin — all governing stress and appetite — '
        'are thrown into imbalance by poor sleep, contributing to weight gain and anxiety.\n\n'
        'Practical steps for better sleep:\n'
        '• Keep a consistent sleep and wake time, even on weekends.\n'
        '• Avoid screens 1 hour before bed — blue light suppresses melatonin.\n'
        '• Keep your bedroom cool (18–20°C) and dark.\n'
        '• Avoid caffeine after 2pm.\n'
        '• If you can\'t sleep after 20 minutes, get up and do something calm until you feel sleepy.',
  ),
  const Article(
    id: 'a4',
    title: 'Understanding Mental Health: Breaking the Stigma',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'Mental health is health. Here\'s why silence is the biggest barrier to recovery.',
    author: 'Dr. Tariq Hassan',
    readTime: '5 min read',
    category: 'Mental Health',
    content:
        'One in four people globally will experience a mental health condition in their lifetime. '
        'Yet the majority suffer in silence, held back by stigma, shame, or a belief that they '
        'should be able to "just push through it."\n\n'
        'Mental illnesses are medical conditions — changes in brain chemistry, structure, and '
        'function. Depression involves altered levels of serotonin, dopamine, and norepinephrine. '
        'Anxiety disorders reflect dysregulation in the amygdala\'s threat-processing circuits. '
        'These are not character flaws.\n\n'
        'Stigma causes enormous harm. It delays help-seeking by an average of 11 years from the '
        'onset of symptoms. It leads to social isolation, job loss, and family breakdown — making '
        'the illness worse.\n\n'
        'How to break the cycle:\n'
        '• Talk openly about mental health in everyday conversations.\n'
        '• Correct misinformation when you hear it.\n'
        '• Share your own experiences if you feel safe to do so.\n'
        '• Support friends and family without judgment — ask "how can I help?" not "why can\'t '
        'you just be positive?"\n\n'
        'Effective treatments exist. CBT (cognitive behavioral therapy) has strong evidence for '
        'depression and anxiety. Medication helps many people. The earlier someone gets help, '
        'the better the outcome.',
  ),
  const Article(
    id: 'a5',
    title: 'Diabetes Prevention: Small Changes, Big Results',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'Type 2 diabetes is largely preventable. Here\'s the evidence-based guide.',
    author: 'Dr. Asma Riaz',
    readTime: '5 min read',
    category: 'Preventive Care',
    content:
        'Type 2 diabetes affects over 400 million people globally and is among the fastest-growing '
        'chronic diseases. The critical truth: it is largely preventable — and even reversible in '
        'its early stages.\n\n'
        'The most powerful preventive tool is modest weight loss. The landmark Diabetes Prevention '
        'Program showed that losing just 5–7% of body weight (about 5kg for a 70kg person) reduces '
        'diabetes risk by 58%.\n\n'
        'Physical activity is equally important. 150 minutes per week of moderate-intensity '
        'activity (brisk walking, swimming, cycling) is the target. Exercise improves insulin '
        'sensitivity — your cells become better at using glucose.\n\n'
        'Dietary strategies that work:\n'
        '• Reduce refined carbohydrates (white rice, white bread, sugary drinks)\n'
        '• Increase dietary fiber — slows glucose absorption\n'
        '• Choose whole grains over processed grains\n'
        '• Eat protein and fat before carbohydrates at meals\n'
        '• Limit alcohol — it\'s sugar-dense and impairs glucose regulation\n\n'
        'Sleep and stress management matter too. Poor sleep raises cortisol and impairs insulin '
        'sensitivity. Chronic stress causes persistent elevated blood glucose.\n\n'
        'If you have a family history of diabetes, get your fasting blood sugar tested annually. '
        'Prediabetes — blood sugar slightly above normal — is a crucial window to intervene.',
  ),
  const Article(
    id: 'a6',
    title: 'Exercise and Heart Health: What the Research Shows',
    imageAsset: 'assets/images/healthArticle.png',
    summary: 'How much, how often, and what type of exercise is best for your cardiovascular system.',
    author: 'Dr. Ayesha Khan',
    readTime: '6 min read',
    category: 'Cardiology',
    content:
        'Cardiovascular disease remains the leading cause of death worldwide, claiming over 17 '
        'million lives annually. Yet regular physical activity can reduce your heart disease risk '
        'by 35% — a benefit comparable to the best medications.\n\n'
        'How exercise protects your heart:\n'
        '• Lowers LDL ("bad") cholesterol and raises HDL ("good") cholesterol\n'
        '• Reduces resting blood pressure by 4–9 mmHg on average\n'
        '• Strengthens the heart muscle, improving pumping efficiency\n'
        '• Reduces inflammatory markers like CRP\n'
        '• Improves blood vessel flexibility and endothelial function\n'
        '• Helps maintain healthy weight, reducing cardiac workload\n\n'
        'The WHO recommendation: 150–300 minutes of moderate aerobic activity per week, or '
        '75–150 minutes of vigorous activity, plus muscle-strengthening twice a week.\n\n'
        'What counts as cardio? Brisk walking, cycling, swimming, dancing, jogging — anything '
        'that raises your heart rate to 50–70% of maximum for moderate, 70–85% for vigorous.\n\n'
        'For people who have been sedentary, start with just 10 minutes daily and gradually build '
        'up. Even this produces measurable cardiovascular benefit.\n\n'
        'One caution: very high-intensity exercise without adequate recovery (overtraining syndrome) '
        'can paradoxically increase cardiac risk markers. Consistency matters more than intensity.',
  ),
];

// ── Bookmarked Articles Provider ──────────────────────────────────────────────

class ArticleBookmarkNotifier extends StateNotifier<Set<String>> {
  ArticleBookmarkNotifier() : super(const {});

  void toggle(String articleId) {
    final next = Set<String>.from(state);
    if (next.contains(articleId)) {
      next.remove(articleId);
    } else {
      next.add(articleId);
    }
    state = next;
  }

  bool isBookmarked(String articleId) => state.contains(articleId);
}

final articleBookmarkProvider =
    StateNotifierProvider<ArticleBookmarkNotifier, Set<String>>(
  (ref) => ArticleBookmarkNotifier(),
);
