class Question {
  final String id;
  final String subject;
  final int classLevel;
  final String question;
  final String solution;
  const Question(this.id,this.subject,this.classLevel,this.question,this.solution);
}

const List<Question> questionBank = [
  Question('q1','Mathematics',9,'Solve: 3x + 7 = 22','3x + 7 = 22\n3x = 22 - 7 = 15\nx = 15 / 3 = 5'),
  Question('q2','Mathematics',9,'Find the value of (a+b)^2 if a=3, b=4','(a+b)^2 = (3+4)^2 = 7^2 = 49.\nCheck: a^2+2ab+b^2 = 9+24+16 = 49.'),
  Question('q3','Mathematics',9,'Factorize: x^2 + 5x + 6','Find two numbers with sum 5 and product 6: 2 and 3.\nx^2+5x+6 = (x+2)(x+3).'),
  Question('q4','Mathematics',10,'Solve by factorization: x^2 - 5x + 6 = 0','x^2-5x+6 = (x-2)(x-3) = 0\nSo x = 2 or x = 3.'),
  Question('q5','Mathematics',10,'Find the discriminant of 2x^2 - 4x + 1 = 0','Discriminant = b^2 - 4ac = (-4)^2 - 4(2)(1) = 16 - 8 = 8.\nPositive, so roots are real and unequal.'),
  Question('q6','Mathematics',10,'If A = {1,2,3} and B = {3,4}, find A union B and A intersection B','A union B = {1,2,3,4} (all elements).\nA intersection B = {3} (common element).'),
  Question('q7','Mathematics',9,'Simplify: (2^3 x 2^4) / 2^5','Add powers when multiplying: 2^7. Subtract when dividing: 2^(7-5) = 2^2 = 4.'),
  Question('q8','Mathematics',10,'Find the slope of the line through (2,3) and (6,11)','Slope m = (11-3)/(6-2) = 8/4 = 2.'),
  Question('q9','Physics',9,'A car travels 100 m in 5 s. Find its speed.','Speed = distance / time = 100 / 5 = 20 m/s.'),
  Question('q10','Physics',9,'Define acceleration and give its SI unit.','Acceleration is the rate of change of velocity.\nSI unit: metre per second squared (m/s^2).'),
  Question('q11','Physics',10,'State Ohm\'s law.','The current through a conductor is directly proportional to the voltage across it, at constant temperature: V = IR.'),
  Question('q12','Physics',10,'A resistor of 6 ohm carries 2 A. Find the voltage.','V = IR = 2 x 6 = 12 V.'),
  Question('q13','Physics',9,'Convert 72 km/h into m/s.','72 km/h = 72 x 1000 / 3600 = 20 m/s.\nShortcut: multiply by 5/18.'),
  Question('q14','Physics',10,'What is the focal length of a lens of power +2 D?','f = 1/P = 1/2 = 0.5 m = 50 cm. Positive power means a convex lens.'),
  Question('q15','Chemistry',9,'Write the chemical formula of sulphuric acid and name its elements.','H2SO4. Elements: hydrogen (2), sulphur (1), oxygen (4).'),
  Question('q16','Chemistry',9,'Balance: H2 + O2 -> H2O','2H2 + O2 -> 2H2O.\nLeft: 4 H, 2 O. Right: 4 H, 2 O. Balanced.'),
  Question('q17','Chemistry',10,'What is the pH of a neutral solution? Give one example.','pH 7 is neutral. Example: pure water.'),
  Question('q18','Chemistry',10,'Define an acid according to Arrhenius.','An acid is a substance that produces H+ ions when dissolved in water, e.g. HCl.'),
  Question('q19','Chemistry',9,'Find the molar mass of CO2 (C=12, O=16).','Molar mass = 12 + 2(16) = 44 g/mol.'),
  Question('q20','Chemistry',10,'Name the gas produced when zinc reacts with dilute HCl.','Hydrogen gas: Zn + 2HCl -> ZnCl2 + H2.'),
  Question('q21','Biology',9,'What is the powerhouse of the cell and why?','The mitochondrion, because it produces most of the cell\'s energy (ATP) through respiration.'),
  Question('q22','Biology',9,'Define photosynthesis and write its equation.','Photosynthesis is how green plants make glucose from carbon dioxide and water using sunlight.\n6CO2 + 6H2O -> C6H12O6 + 6O2.'),
  Question('q23','Biology',10,'What is the function of red blood cells?','They carry oxygen from the lungs to body tissues using haemoglobin, and bring back carbon dioxide.'),
  Question('q24','Biology',10,'Name the organ that filters blood and makes urine.','The kidney. Its filtering units are called nephrons.'),
  Question('q25','Biology',9,'Differentiate between plant and animal cells (one point).','Plant cells have a cell wall and chloroplasts; animal cells do not.'),
  Question('q26','English',9,'Change into passive voice: \'Ali wrote a letter.\'','A letter was written by Ali.\n(Object becomes subject; verb becomes \'was written\'.)'),
  Question('q27','English',9,'Fill in the blank: He has been studying ___ 2020. (since/for)','since - used with a point of time (2020). \'For\' is used with a duration, e.g. for two years.'),
  Question('q28','English',10,'Give the synonym and antonym of \'brave\'.','Synonym: courageous / fearless.\nAntonym: cowardly.'),
  Question('q29','English',10,'Change into indirect speech: He said, \'I am busy.\'','He said that he was busy.\n(Present \'am\' changes to past \'was\'.)'),
  Question('q30','English',10,'Use \'look after\' in a sentence.','We should look after our parents in their old age.\n(\'Look after\' means to take care of.)'),
];
