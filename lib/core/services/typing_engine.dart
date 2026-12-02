import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../shared/models/typing_result.dart';

class TypingEngine {
  final String passage;
  String input = '';
  int backspaces = 0;
  DateTime? startedAt, pausedAt, _lastKeyAt;
  Duration pausedDuration = Duration.zero;
  final List<int> _intervals = [];
  final Map<String,int> mistakes = {};
  TypingEngine(this.passage);
  void start() { startedAt ??= DateTime.now(); pausedAt = null; }
  void pause() { if (startedAt != null && pausedAt == null) pausedAt = DateTime.now(); }
  void resume() { if (pausedAt != null) { pausedDuration += DateTime.now().difference(pausedAt!); pausedAt = null; } }
  void _recordKey() {
    final now=DateTime.now();
    if(_lastKeyAt!=null){final interval=now.difference(_lastKeyAt!).inMilliseconds;if(interval>0&&interval<10000)_intervals.add(interval);}
    _lastKeyAt=now;
  }
  void add(String value) { start(); for(final ch in value.split('')){_recordKey();input+=ch;_recordMistake(input.length-1);} }
  void replaceInput(String value) {
    if (value.length < input.length) {backspaces += input.length - value.length;}
    if (value.isNotEmpty) start();
    if(value.length>input.length){for(var i=input.length;i<value.length;i++){_recordKey();_recordMistake(i,value);}}
    input = value;
  }
  void _recordMistake(int index,[String? source]){final typed=source??input;if(index<passage.length&&index<typed.length&&typed[index]!=passage[index]){final key=passage[index].toLowerCase();mistakes[key]=(mistakes[key]??0)+1;}}
  void backspace() { if (input.isNotEmpty) { input = input.substring(0, input.length - 1); backspaces++; } }
  int get correct {var count=0;for(var i=0;i<min(input.length,passage.length);i++){if(input[i]==passage[i])count++;}return count;}
  int get compared => min(input.length, passage.length).toInt();
  int get incorrect => compared - correct;
  int get extra => max(0, input.length - passage.length).toInt();
  int get missed => max(0, passage.length - input.length).toInt();
  int get elapsedSeconds {if(startedAt==null)return 1;final end=pausedAt??DateTime.now();return max(1,end.difference(startedAt!).inSeconds-pausedDuration.inSeconds).toInt();}
  double get rawWpm => input.length/5/(elapsedSeconds/60);
  double get wpm => max(0,(correct-incorrect)/5/(elapsedSeconds/60)).toDouble();
  double get accuracy => input.isEmpty?100:correct/input.length*100;
  double get cpm => correct/(elapsedSeconds/60);
  int get reactionTimeMs => _intervals.isEmpty?0:(_intervals.reduce((a,b)=>a+b)/_intervals.length).round();
  double get consistency {
    if(_intervals.length<2)return accuracy;
    final mean=_intervals.reduce((a,b)=>a+b)/_intervals.length;
    final variance=_intervals.map((v)=>pow(v-mean,2)).reduce((a,b)=>a+b)/_intervals.length;
    final cv=sqrt(variance)/max(1,mean);
    return (100-cv*100).clamp(0,100).toDouble();
  }
  bool get isComplete => input.length >= passage.length;
  TypingResult result({int? durationSeconds,String mode='Time'}) {
    final duration=max(1,durationSeconds??elapsedSeconds).toInt();final minutes=duration/60;
    return TypingResult(id:const Uuid().v4(),date:DateTime.now(),wpm:max(0,(correct-incorrect)/5/minutes).toDouble(),rawWpm:input.length/5/minutes,accuracy:accuracy,cpm:correct/minutes,consistency:consistency,correctCharacters:correct,incorrectCharacters:incorrect,extraCharacters:extra,missedCharacters:missed,backspaces:backspaces,durationSeconds:duration,mode:mode,reactionTimeMs:reactionTimeMs,mistakes:Map.unmodifiable(mistakes));
  }
}
