class TypingResult {
  final String id;
  final DateTime date;
  final double wpm, rawWpm, accuracy, cpm, consistency;
  final int correctCharacters, incorrectCharacters, extraCharacters, missedCharacters, backspaces;
  final int durationSeconds, reactionTimeMs;
  final String mode;
  final Map<String,int> mistakes;
  const TypingResult({
    required this.id, required this.date, required this.wpm, required this.rawWpm,
    required this.accuracy, required this.cpm, required this.consistency,
    required this.correctCharacters, required this.incorrectCharacters,
    required this.extraCharacters, required this.missedCharacters,
    required this.backspaces, required this.durationSeconds, this.mode = 'Time',
    this.reactionTimeMs = 0, this.mistakes = const {},
  });
  int get totalCharacters => correctCharacters + incorrectCharacters + extraCharacters + missedCharacters;
  int get wordsTyped => (correctCharacters / 5).floor();
  Map<String,dynamic> toJson()=>{
    'id':id,'date':date.toIso8601String(),'wpm':wpm,'rawWpm':rawWpm,'accuracy':accuracy,'cpm':cpm,'consistency':consistency,
    'correct':correctCharacters,'incorrect':incorrectCharacters,'extra':extraCharacters,'missed':missedCharacters,
    'backspaces':backspaces,'duration':durationSeconds,'mode':mode,'reactionTimeMs':reactionTimeMs,'mistakes':mistakes,
  };
  factory TypingResult.fromJson(Map<String,dynamic> j)=>TypingResult(
    id:j['id'] as String,date:DateTime.parse(j['date'] as String),wpm:(j['wpm'] as num).toDouble(),rawWpm:(j['rawWpm'] as num).toDouble(),
    accuracy:(j['accuracy'] as num).toDouble(),cpm:(j['cpm'] as num).toDouble(),consistency:(j['consistency'] as num?)?.toDouble()??0,
    correctCharacters:(j['correct'] as num).toInt(),incorrectCharacters:(j['incorrect'] as num).toInt(),extraCharacters:(j['extra'] as num).toInt(),
    missedCharacters:(j['missed'] as num).toInt(),backspaces:(j['backspaces'] as num).toInt(),durationSeconds:(j['duration'] as num).toInt(),
    mode:j['mode'] as String? ?? 'Time',reactionTimeMs:(j['reactionTimeMs'] as num?)?.toInt()??0,
    mistakes:(j['mistakes'] as Map?)?.map((k,v)=>MapEntry(k.toString(),(v as num).toInt()))??const {},
  );
}
