import '../models/health_article.dart';

const List<String> healthCategories = [
  'Heart Health',
  'Diabetes',
  'Nutrition',
  'Mental Wellness',
  'Physical Activity',
  'Sleep',
];

const List<HealthArticle> healthArticles = [
  HealthArticle(
    id: '1',
    title: 'Understanding Heart Health',
    description: 'Learn about your heart and how to support its health.',
    category: 'Heart Health',
    readingTimeMinutes: 4,
    content: '''
Your heart is a muscular organ that pumps blood throughout your body.Blood carries oxygen and nutrients that your body needs to function.

Healthy habits can support your heart:
• Eat a balanced diet with fruits and vegetables.
• Stay physically active.
• Get enough sleep.
• Avoid smoking.
• Attend regular health checkups.

Small, consistent habits can make a positive difference over time.
''',
  ),
  HealthArticle(
    id: '2',
    title: 'Understanding Blood Pressure',
    description: 'Discover what blood pressure means and why it matters.',
    category: 'Heart Health',
    readingTimeMinutes: 3,
    content: '''
Blood pressure measures the force of blood against the walls of your arteries.

It is recorded using two numbers:
• Systolic pressure: pressure when the heart beats.
• Diastolic pressure: pressure when the heart rests between beats.

Regular monitoring and healthy lifestyle habits can help support healthy blood pressure.

A healthcare professional can explain your readings and whether any followup is needed.
''',
  ),
  HealthArticle(
    id: '3',
    title: 'Introduction to Diabetes',
    description: 'Understand diabetes and how it affects the body.',
    category: 'Diabetes',
    readingTimeMinutes: 4,
    content: '''
Diabetes is a condition that affects how the body manages blood glucose, also known as blood sugar.

Insulin is a hormone that helps glucose enter cells to provide energy.

Common types include:
• Type 1 diabetes
• Type 2 diabetes
• Gestational diabetes

People with diabetes may need regular monitoring and support from healthcare professionals.

Learning about the condition can help people make informed health decisions.
''',
  ),
  HealthArticle(
    id: '4',
    title: 'Healthy Habits for Blood Sugar',
    description: 'Explore everyday habits that support blood sugar management.',
    category: 'Diabetes',
    readingTimeMinutes: 3,
    content: '''
Blood sugar management is an important part of diabetes care.

Some habits that may help include:
• Eating balanced meals.
• Staying physically active.
• Following a healthcare professional's advice.
• Monitoring blood glucose when recommended.
• Taking prescribed medication as directed.

Individual needs can differ, so people with diabetes should discuss their care plan with a qualified healthcare professional.
''',
  ),
  HealthArticle(
    id: '5',
    title: 'Building a Balanced Diet',
    description: 'Learn the basics of balanced and varied nutrition.',
    category: 'Nutrition',
    readingTimeMinutes: 3,
    content: '''
A balanced diet provides the nutrients your body needs for energy, growth, and everyday activities.

A varied eating pattern can include:
• Fruits and vegetables.
• Whole grains.
• Proteinrich foods.
• Dairy or suitable alternatives.
• Healthy sources of fats.
• Enough water.

Different people have different nutritional needs. Variety and balance are more important than following a strict food rule.
''',
  ),
  HealthArticle(
    id: '6',
    title: 'Why Staying Hydrated Matters',
    description: 'Understand the role of water in everyday body functions.',
    category: 'Nutrition',
    readingTimeMinutes: 2,
    content: '''
Water supports many important functions in the body.

It helps regulate body temperature, transport nutrients, and support digestion.

Helpful hydration habits include:
• Drinking water regularly throughout the day.
• Drinking more when it is hot or during physical activity.
• Including waterrich foods such as fruits and vegetables.

Thirst, activity, weather, and individual health can affect how much water a person needs.
''',
  ),
  HealthArticle(
    id: '7',
    title: 'Understanding Mental Wellness',
    description: 'Explore why emotional and psychological wellbeing matter.',
    category: 'Mental Wellness',
    readingTimeMinutes: 3,
    content: '''
Mental wellness is an important part of overall health. It affects how people think, feel, handle challenges, and connect with others.

Helpful habits may include:
• Maintaining supportive relationships.
• Making time for enjoyable activities.
• Getting enough rest.
• Taking breaks when needed.
• Talking to someone trustworthy when facing difficulties.

Seeking help from a qualified professional is a positive step when emotional challenges affect everyday life.
''',
  ),
  HealthArticle(
    id: '8',
    title: 'Benefits of Regular Physical Activity',
    description: 'Discover how movement supports overall health.',
    category: 'Physical Activity',
    readingTimeMinutes: 3,
    content: '''
Physical activity supports the heart, muscles, bones, and mental wellbeing.

Examples of movement include:
• Walking.
• Cycling.
• Dancing.
• Swimming.
• Playing sports.
• Stretching.

Choose activities that are enjoyable and appropriate for your abilities. Start comfortably and build consistency over time.
''',
  ),
  HealthArticle(
    id: '9',
    title: 'Understanding the Importance of Sleep',
    description: 'Learn how sleep supports your body and mind.',
    category: 'Sleep',
    readingTimeMinutes: 3,
    content: '''
Sleep gives your body and brain time to rest and recover.

Good sleep supports:
• Memory and learning.
• Mood and emotional wellbeing.
• Immune system function.
• Concentration.
• General physical health.

A regular sleep schedule and a comfortable sleeping environment can help support better sleep habits.
''',
  ),
  HealthArticle(
    id: '10',
    title: 'Tips for a Better Sleep Routine',
    description: 'Explore simple habits that can improve sleep quality.',
    category: 'Sleep',
    readingTimeMinutes: 2,
    content: '''
A consistent sleep routine can make it easier to get enough rest.

Try these habits:
• Go to bed and wake up at consistent times.
• Keep your bedroom comfortable and quiet.
• Reduce screen use before bedtime.
• Avoid heavy meals close to bedtime.
• Make time to relax before sleeping.

If sleep difficulties continue and affect daily life, consider speaking with a healthcare professional.
''',
  ),
];
