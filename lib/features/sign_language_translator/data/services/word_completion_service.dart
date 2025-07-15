class WordCompletionService {
  // Common words organized by first letter
  static const Map<String, List<String>> _commonWords = {
    'A': ['A', 'AM', 'AND', 'ARE', 'ALL', 'ALSO', 'AN', 'ANY', 'AS', 'AT', 'ABOUT', 'AFTER', 'AGAIN', 'AGAINST', 'ALWAYS'],
    'B': ['BE', 'BUT', 'BY', 'BACK', 'BECAUSE', 'BEFORE', 'BEING', 'BETWEEN', 'BOTH', 'BAD', 'BEST', 'BETTER', 'BIG', 'BRING'],
    'C': ['CAN', 'COME', 'COULD', 'CALL', 'CARE', 'CASE', 'CHANGE', 'CHILD', 'CLOSE', 'COLD', 'COLOR', 'COMPLETE', 'COOL'],
    'D': ['DO', 'DON\'T', 'DOWN', 'DAY', 'DIFFERENT', 'DOES', 'DONE', 'DURING', 'DARK', 'DEAD', 'DEEP', 'DEVELOP', 'DOOR'],
    'E': ['END', 'EVEN', 'EVER', 'EVERY', 'EACH', 'EARLY', 'EASY', 'EAT', 'EFFORT', 'EITHER', 'ELSE', 'ENOUGH', 'ENTER'],
    'F': ['FOR', 'FROM', 'FIRST', 'FIND', 'FACE', 'FACT', 'FAMILY', 'FAR', 'FAST', 'FEEL', 'FEW', 'FIELD', 'FINAL', 'FIRE'],
    'G': ['GET', 'GO', 'GOOD', 'GREAT', 'GROUP', 'GIVE', 'GOING', 'GONE', 'GAME', 'GENERAL', 'GIRL', 'GLASS', 'GOVERNMENT'],
    'H': ['HE', 'HIS', 'HER', 'HAVE', 'HAD', 'HAS', 'HOW', 'HELP', 'HERE', 'HIGH', 'HOLD', 'HOME', 'HOUSE', 'HUMAN'],
    'I': ['I', 'IN', 'IS', 'IT', 'IF', 'INTO', 'IMPORTANT', 'INCLUDE', 'INSTEAD', 'INTEREST', 'ISSUE', 'ITSELF', 'IDEA'],
    'J': ['JUST', 'JOB', 'JOIN', 'JUMP', 'JUDGE', 'JUNE', 'JULY', 'JANUARY', 'JEALOUS', 'JOKE', 'JOURNEY', 'JOY'],
    'K': ['KNOW', 'KEEP', 'KIND', 'KILL', 'KEY', 'KITCHEN', 'KNEE', 'KNIFE', 'KNOCK', 'KNOWLEDGE'],
    'L': ['LIKE', 'LOOK', 'LITTLE', 'LAST', 'LONG', 'LIFE', 'LIVE', 'LARGE', 'LEAVE', 'LEARN', 'LEFT', 'LESS', 'LIGHT'],
    'M': ['MY', 'ME', 'MORE', 'MAKE', 'MOST', 'MUCH', 'MOVE', 'MIGHT', 'MONEY', 'MEMBER', 'MIND', 'MOTHER', 'MUST'],
    'N': ['NOT', 'NOW', 'NO', 'NEW', 'NEED', 'NEVER', 'NEXT', 'NIGHT', 'NOTHING', 'NUMBER', 'NEAR', 'NATIONAL', 'NATURE'],
    'O': ['OF', 'ON', 'OR', 'ONE', 'ONLY', 'OTHER', 'OVER', 'OUT', 'OWN', 'OPEN', 'OFTEN', 'OFFICE', 'ORGANIZATION'],
    'P': ['PEOPLE', 'PERSON', 'PLACE', 'PART', 'PROBLEM', 'PROGRAM', 'POWER', 'PLAY', 'POINT', 'POLITICAL', 'PROVIDE'],
    'Q': ['QUESTION', 'QUITE', 'QUALITY', 'QUICK', 'QUIETLY', 'QUARTER', 'QUEEN', 'QUOTE'],
    'R': ['RIGHT', 'REAL', 'REALLY', 'ROOM', 'RUN', 'RATHER', 'REASON', 'REMEMBER', 'RESULT', 'ROAD', 'ROCK', 'ROLE'],
    'S': ['SO', 'SHE', 'SOME', 'SAME', 'SHOULD', 'STILL', 'SUCH', 'SMALL', 'SCHOOL', 'SYSTEM', 'SECOND', 'SERVICE'],
    'T': ['THE', 'TO', 'THAT', 'THIS', 'THEY', 'THEIR', 'THEM', 'THINK', 'THAN', 'THROUGH', 'TIME', 'TOGETHER', 'TODAY'],
    'U': ['UP', 'US', 'USE', 'USED', 'UNDER', 'UNTIL', 'UPON', 'UNDERSTAND', 'UNIT', 'UNIVERSITY', 'UNLESS', 'UNITED'],
    'V': ['VERY', 'VIEW', 'VOICE', 'VALUE', 'VARIOUS', 'VISIT', 'VOTE', 'VERSUS', 'VILLAGE', 'VISION', 'VOLUME'],
    'W': ['WILL', 'WITH', 'WOULD', 'WHAT', 'WHEN', 'WHERE', 'WHICH', 'WHO', 'WHY', 'WELL', 'WORK', 'WORLD', 'WANT'],
    'X': ['X', 'XEROX', 'XRAY'],
    'Y': ['YOU', 'YOUR', 'YEAR', 'YES', 'YET', 'YOUNG', 'YOURSELF', 'YELLOW', 'YESTERDAY'],
    'Z': ['ZERO', 'ZONE', 'ZIP', 'ZOOM'],
  };

  // Dictionary of valid words (simplified for demo)
  static final Set<String> _validWords = {
    // Add all common words to the valid words set
    for (final wordList in _commonWords.values)
      for (final word in wordList) word,
    // Add some additional words
    'HELLO', 'WORLD', 'THANKS', 'PLEASE', 'SORRY', 'EXCUSE', 'WELCOME',
    'WATER', 'FOOD', 'HUNGRY', 'THIRSTY', 'TIRED', 'HAPPY', 'SAD',
    'HELP', 'STOP', 'START', 'FINISH', 'CONTINUE', 'WAIT', 'HURRY',
    'BATHROOM', 'KITCHEN', 'BEDROOM', 'LIVING', 'OFFICE', 'SCHOOL',
    'MORNING', 'AFTERNOON', 'EVENING', 'NIGHT', 'TODAY', 'TOMORROW',
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY',
  };

  Future<List<String>> getWordSuggestions(String partialWord) async {
    if (partialWord.isEmpty) return [];
    
    final upperPartial = partialWord.toUpperCase();
    final suggestions = <String>[];
    
    // Get words starting with the first letter
    final firstLetter = upperPartial[0];
    final commonWordsForLetter = _commonWords[firstLetter] ?? [];
    
    // Find words that start with the partial word
    for (final word in commonWordsForLetter) {
      if (word.startsWith(upperPartial) && word != upperPartial) {
        suggestions.add(word);
      }
    }
    
    // Also check other valid words
    for (final word in _validWords) {
      if (word.startsWith(upperPartial) && 
          word != upperPartial && 
          !suggestions.contains(word)) {
        suggestions.add(word);
      }
    }
    
    // Sort by length (shorter words first) and then alphabetically
    suggestions.sort((a, b) {
      final lengthComparison = a.length.compareTo(b.length);
      if (lengthComparison != 0) return lengthComparison;
      return a.compareTo(b);
    });
    
    // Return top 5 suggestions
    return suggestions.take(5).toList();
  }

  Future<bool> isValidWord(String word) async {
    if (word.isEmpty) return false;
    
    final upperWord = word.toUpperCase();
    return _validWords.contains(upperWord);
  }

  Future<List<String>> getCommonWords(String startingLetter) async {
    final upperLetter = startingLetter.toUpperCase();
    return _commonWords[upperLetter]?.take(10).toList() ?? [];
  }

  /// Add a custom word to the dictionary
  Future<void> addCustomWord(String word) async {
    if (word.isNotEmpty) {
      _validWords.add(word.toUpperCase());
    }
  }

  /// Get word completion confidence based on how common the word is
  double getWordCompletionConfidence(String word) {
    if (word.isEmpty) return 0.0;
    
    final upperWord = word.toUpperCase();
    
    // Check if it's a very common word (first letter common words)
    final firstLetter = upperWord[0];
    final commonWordsForLetter = _commonWords[firstLetter] ?? [];
    
    if (commonWordsForLetter.contains(upperWord)) {
      final index = commonWordsForLetter.indexOf(upperWord);
      // More common words (earlier in list) get higher confidence
      return (1.0 - (index / commonWordsForLetter.length.toDouble())) * 0.9 + 0.1;
    }
    
    // Check if it's in valid words
    if (_validWords.contains(upperWord)) {
      return 0.5; // Medium confidence for valid but less common words
    }
    
    // Check if it's a reasonable length
    if (upperWord.length >= 2 && upperWord.length <= 15) {
      return 0.3; // Low confidence for unknown but reasonable words
    }
    
    return 0.1; // Very low confidence for unusual words
  }

  /// Auto-complete a partial word based on most likely completion
  Future<String?> autoCompleteWord(String partialWord) async {
    if (partialWord.isEmpty) return null;
    
    final suggestions = await getWordSuggestions(partialWord);
    
    if (suggestions.isNotEmpty) {
      // Return the most likely completion (first suggestion)
      return suggestions.first;
    }
    
    return null;
  }
} 