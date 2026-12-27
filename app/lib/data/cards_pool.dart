import 'package:letters_app/l10n/strings.dart';
class PromptCard {
  final String id;
  final String title;
  final String prompt;
  final String emoji;
  final int color; // 卡片主题色 ARGB
  final String titleEn;
  final String promptEn;

  const PromptCard({
    required this.id,
    required this.title,
    required this.prompt,
    required this.emoji,
    required this.color,
    required this.titleEn,
    required this.promptEn,
  });

  String get displayTitle => Lang.isEn ? titleEn : title;
  String get displayPrompt => Lang.isEn ? promptEn : prompt;
}

/// 30 张随机灵感卡片：不写也行，顺着聊两句更好
const List<PromptCard> kPromptCards = [
  PromptCard(id: 'movie', title: '今日片名', prompt: '如果今天是一部电影，你会给它起个什么片名？（不起名也行，就当抽了张海报）', emoji: '🎬', color: 0xFFC9795B, titleEn: 'Today\'s Movie Title', promptEn: 'If today were a film, what would you title it? (Even just picking the poster counts.)'),
  PromptCard(id: 'tiny_light', title: '微小的光', prompt: '今天有没有一个不到三秒、却让你觉得「还不错」的小瞬间？', emoji: '✨', color: 0xFFD3A053, titleEn: 'A Tiny Light', promptEn: 'Was there a moment under three seconds long today that made you think, \'that was nice\'?'),
  PromptCard(id: 'ear', title: '耳朵先知道', prompt: '此刻你耳边是什么声音？空调声、雨声、还是楼下隐隐约约的人声？', emoji: '🎧', color: 0xFF7B95B5, titleEn: 'What Your Ears Know', promptEn: 'What can you hear right now? The hum of air conditioning, rain, or distant voices downstairs?'),
  PromptCard(id: 'smell', title: '奇怪的味道', prompt: '今天有没有闻到一种让你停下脚步、或者突然想起某个地方的味道？', emoji: '🌿', color: 0xFF7FA285, titleEn: 'A Familiar Scent', promptEn: 'Did a scent stop you in your tracks today, or suddenly remind you of somewhere you used to be?'),
  PromptCard(id: 'cup', title: '给手边的小东西写句话', prompt: '看看手边离你最近的一件小东西（杯子、充电线、笔），给它写句悄悄话。', emoji: '☕', color: 0xFFB68663, titleEn: 'Note to an Object Nearby', promptEn: 'Look at the closest little thing near you (a mug, a cable, a pen) and whisper a few words to it.'),
  PromptCard(id: 'forgive', title: '无条件原谅卡', prompt: '今天有哪件事没做好？把它写在这里，或者干脆不写——今天先不责怪自己。', emoji: '🫂', color: 0xFFCE8E8A, titleEn: 'Forgive Yourself Card', promptEn: 'Did anything go wrong today? Write it here — or don\'t. Either way, no blaming yourself today.'),
  PromptCard(id: 'useless_beauty', title: '无用之美', prompt: '记录一个今天看到的「完全没用、但就是很好看/很可爱」的东西。', emoji: '🌷', color: 0xFFD28C9C, titleEn: 'Useless Beauty', promptEn: 'Record one thing you saw today that was completely useless, yet beautiful or adorable.'),
  PromptCard(id: 'secret_code', title: '未来的暗号', prompt: '给将来拆开这封信的自己留一个暗号、一句口头禅，或者只有你们懂的梗。', emoji: '🔑', color: 0xFF8E7EB8, titleEn: 'A Secret Code', promptEn: 'Leave a passphrase, a favorite catchphrase, or an inside joke for the person you\'ll be when you open this.'),
  PromptCard(id: 'sky', title: '抬头看一眼', prompt: '现在抬头看一眼窗外或天花板。如果没有窗，就想象一下此刻外面的天是什么颜色。', emoji: '☁️', color: 0xFF7BA7CC, titleEn: 'Look Up', promptEn: 'Look up at the sky or the ceiling. If there\'s no window, imagine the color of the sky outside right now.'),
  PromptCard(id: 'hungry', title: '今天喂饱自己了吗', prompt: '今天吃到最好吃的一口是什么？如果还没吃，最想来一口什么？', emoji: '🍊', color: 0xFFD99652, titleEn: 'Have You Eaten Well?', promptEn: 'What was the tastiest bite you had today? Or what are you craving right now?'),
  PromptCard(id: 'shoulder', title: '拍拍肩', prompt: '写一句你此刻最想听到别人对你说的、不带任何建议的安慰话。', emoji: '🤍', color: 0xFFB5A493, titleEn: 'A Gentle Pat on the Shoulder', promptEn: 'Write one sentence you\'d love to hear from someone right now — pure comfort, with zero advice.'),
  PromptCard(id: 'color', title: '给心情选个颜色', prompt: '今天的心情如果涂成一块颜色，会是什么色？奶白、灰蓝、橘红还是别的？', emoji: '🎨', color: 0xFFC47F6E, titleEn: 'Color of Your Mood', promptEn: 'If today\'s mood were painted in a single color, what would it be? Cream, dusty blue, warm orange?'),
  PromptCard(id: 'stranger', title: '路过的陌生人', prompt: '今天有没有瞥见过一个有趣的陌生人？他穿了什么，在做什么？', emoji: '🚶', color: 0xFF8A9B88, titleEn: 'A Passing Stranger', promptEn: 'Did you spot an interesting stranger today? What were they wearing, and what were they doing?'),
  PromptCard(id: 'body', title: '身体想说的话', prompt: '肩膀酸不酸？眼睛累不累？替你的身体跟它说一句「辛苦啦」，或者替它提个要求。', emoji: '🍵', color: 0xFF89A68F, titleEn: 'What Your Body Says', promptEn: 'Are your shoulders tense? Your eyes tired? Thank your body for carrying you through today.'),
  PromptCard(id: 'old_song', title: '忽然想起的一首歌', prompt: '今天脑子里有没有自动循环起哪句歌词、哪段旋律？哪怕只记得半句。', emoji: '🎵', color: 0xFF8C88B8, titleEn: 'A Tune in Your Head', promptEn: 'Is a lyric or melody looping in your head today? Even half a line is enough.'),
  PromptCard(id: 'tomorrow', title: '明天最小的盼头', prompt: '给明天安排一个最小最小的盼头（比如一杯热豆浆、晒十分钟太阳），或者什么都不安排。', emoji: '🌅', color: 0xFFD89B6A, titleEn: 'One Small Thing for Tomorrow', promptEn: 'Plan one tiny thing to look forward to tomorrow — warm soy milk, ten minutes of sun, or simply rest.'),
  PromptCard(id: 'delete_day', title: '撤回键', prompt: '如果今天可以撤回十分钟，你想撤回哪一段？（不想撤回也很棒）', emoji: '⏪', color: 0xFF8D9EAE, titleEn: 'Undo Button', promptEn: 'If you could rewind ten minutes of today, which part would you take back? (Keeping it all is great too.)'),
  PromptCard(id: 'rain_jar', title: '收藏一个声音', prompt: '如果能把今天的一种声音装进玻璃罐留给以后听，你想装哪一种？', emoji: '🫙', color: 0xFF7FA6AE, titleEn: 'Save a Sound in a Jar', promptEn: 'If you could bottle one sound from today to hear years from now, which sound would you keep?'),
  PromptCard(id: 'high_five', title: '小小得意一下', prompt: '今天有没有一件「别人可能觉得没啥，但我自己做得挺漂亮」的小事？没有也可以硬编一件。', emoji: '🙌', color: 0xFFD28B5C, titleEn: 'A Quiet High-Five', promptEn: 'Did you do one thing today that others might overlook, but you\'re quietly proud of? You can make one up too.'),
  PromptCard(id: 'wind_postcard', title: '风的明信片', prompt: '不用写字。今天抽到的这张卡本身，就是你寄给未来的一张小小明信片。', emoji: '🎐', color: 0xFF87A8B8, titleEn: 'Postcard of the Wind', promptEn: 'No words needed. This card you just drew is already a tiny postcard from today to your future self.'),
  PromptCard(id: 'dream_frag', title: '梦的边角料', prompt: '昨晚做梦了吗？还记得哪怕一个模糊的画面、一种感觉吗？忘了就写「昨晚睡得很沉」。', emoji: '🌙', color: 0xFF7D7FA8, titleEn: 'Fragments of a Dream', promptEn: 'Do you remember a dream from last night? Even a blurry image or a feeling counts.'),
  PromptCard(id: 'lucky', title: '今日好运券', prompt: '在信里存一张「未来可使用的好运券」：凭此信可兑换一次放空、一顿好吃的或一场好觉。', emoji: '🎟️', color: 0xFFD39175, titleEn: 'Good-Luck Coupon', promptEn: 'Save a \'future good-luck coupon\' in this letter: redeemable for a break, a good meal, or a deep night\'s sleep.'),
  PromptCard(id: 'question', title: '问未来的你一个问题', prompt: '随便问将来的自己一个问题。不用是正经问题，问「你后来还爱吃那家店吗」就很好。', emoji: '💌', color: 0xFFC2756B, titleEn: 'Ask Your Future Self', promptEn: 'Ask your future self any question. It doesn\'t have to be deep — \'Do you still love that noodle place?\' is perfect.'),
  PromptCard(id: 'cloud_zoo', title: '今天的云像什么', prompt: '今天看到的云、树影、墙皮裂纹，有没有像什么奇奇怪怪的东西？', emoji: '🦊', color: 0xFF8EA4BD, titleEn: 'Cloud Zoo', promptEn: 'Did a cloud, a tree shadow, or a crack on the wall look like something silly today?'),
  PromptCard(id: 'nothing', title: '今天无事发生', prompt: '如果今天平平淡淡什么都没发生，那就大大方方写下「今天无事发生」，平安就是好事。', emoji: '🍃', color: 0xFF9AAF8E, titleEn: 'Nothing Special Happened', promptEn: 'If today was plain and uneventful, write \'nothing special happened\' — peace is a good thing.'),
  PromptCard(id: 'warm_hand', title: '手心温度', prompt: '此刻你的手是暖的还是凉的？手心里拿着什么？随便记一笔就好。', emoji: '✋', color: 0xFFCB937E, titleEn: 'Warmth of Your Palm', promptEn: 'Are your palms warm or cool right now? What are you holding? Jot it down just as it is.'),
  PromptCard(id: 'silly_joke', title: '烂梗收容所', prompt: '今天听到或想到什么冷笑话、烂梗、无厘头的话了吗？收容在这里。', emoji: '🦆', color: 0xFFD4AA63, titleEn: 'Bad Joke Shelter', promptEn: 'Heard a corny joke, a pun, or a wonderfully silly line today? Give it a home here.'),
  PromptCard(id: 'quiet_corner', title: '一个安全角落', prompt: '今天有没有哪个地方让你觉得待着很安心（床角、车里、某家店角落）？', emoji: '🛋️', color: 0xFFAD8D74, titleEn: 'A Safe Corner', promptEn: 'Was there a place today where you felt completely at ease — a corner of your bed, a car seat, a cafe?'),
  PromptCard(id: 'wish_random', title: '随机许个小愿', prompt: '不为了实现的愿望，随便替自己许一个小小的心愿吧。', emoji: '🌠', color: 0xFF8E8AB8, titleEn: 'A Small Wish', promptEn: 'Make a small, unserious wish just for yourself. No need for it to come true.'),
  PromptCard(id: 'photo_only', title: '一张照片就够了', prompt: '今天不用组织语言。随手拍一张你眼前看到的东西贴进这封信，就算交代今天了。', emoji: '📷', color: 0xFFB38D73, titleEn: 'One Photo Is Enough', promptEn: 'Skip organizing words today. Snap a photo of whatever is in front of you and call today recorded.'),
];

/// 「奇怪的感觉」质感标签池：说不清道不明的时候，点几个比喻就好
const List<String> kFeelingTags = [
  '像晒过的棉被', '像温掉的白开水', '像傍晚四点的光', '像没拧紧的气泡水',
  '雾蒙蒙的', '钝钝的', '微甜的', '毛茸茸的', '有点生锈', '像退潮的海',
  '轻飘飘的', '像旧信纸', '凉凉的', '热闹的孤独', '松了一口气', '像刚下完雨',
  '脆脆的', '柔软的', '像被轻轻拍了下肩', '亮晶晶的', '空了一块', '涨涨的',
  '像快没电的小夜灯', '暖洋洋的', '酸酸的', '像揉皱的糖纸', '慢半拍', '黏糊糊的',
  '像山顶的风', '安静得发光', '像刚剥开的橘子', '湿漉漉的', '松松软软', '莫名的雀跃',
  '像老收音机杂音', '沉下去的', '透明的', '像晒月亮', '一碰就响', '像春天的困意',
];

/// 寄信动画里随机显示的温柔小句
const List<String> kSendWhispers = [
  '交给时间慢慢保管',
  '火漆已干，来日再拆',
  '过去的你正在收信路上',
  '存好这一刻的心情',
  '不用现在就想明白',
];

const List<String> kFeelingTagsEn = [
  'like a sun-dried quilt',
  'like lukewarm water',
  'like 4 p.m. light',
  'like a loosely capped soda',
  'a little foggy',
  'numb and dull',
  'faintly sweet',
  'soft and fuzzy',
  'a bit rusty',
  'like a low tide',
  'weightless',
  'like old paper',
  'cool to the touch',
  'lonely in a crowd',
  'a breath of relief',
  'like after the rain',
  'crisp and fragile',
  'tender and soft',
  'like a gentle tap on my shoulder',
  'glittering softly',
  'a small hollow inside',
  'swelling quietly',
  'like a nightlight low on battery',
  'toasty and warm',
  'a little sour in my chest',
  'like crumpled candy wrapper',
  'half a beat slower',
  'sticky and heavy',
  'like wind at the summit',
  'glowing quietly',
  'like a freshly peeled orange',
  'damp and dewy',
  'fluffy and relaxed',
  'unexplained flutter of joy',
  'like static on an old radio',
  'sinking gently',
  'transparent and clear',
  'like basking in moonlight',
  'ready to ring at a touch',
  'like spring drowsiness'
];

List<String> localizedFeelings() => Lang.isEn ? kFeelingTagsEn : kFeelingTags;

String localizeTag(String tag) {
  final idxZh = kFeelingTags.indexOf(tag);
  if (idxZh >= 0) return Lang.isEn ? kFeelingTagsEn[idxZh] : tag;
  final idxEn = kFeelingTagsEn.indexOf(tag);
  if (idxEn >= 0) return Lang.isEn ? tag : kFeelingTags[idxEn];
  return tag;
}

List<String> localizedStoredTags(List<String> stored) => stored.map(localizeTag).toList();

PromptCard? promptCardById(String id) {
  for (final c in kPromptCards) {
    if (c.id == id) return c;
  }
  return null;
}

String displayCardTitle(Map<String, dynamic> extra) {
  final id = extra['card_id'] as String?;
  if (id != null) {
    final c = promptCardById(id);
    if (c != null) return c.displayTitle;
  }
  return (extra['card_title'] as String?) ?? tr('灵感卡片');
}

String displayCardPrompt(Map<String, dynamic> extra) {
  final id = extra['card_id'] as String?;
  if (id != null) {
    final c = promptCardById(id);
    if (c != null) return c.displayPrompt;
  }
  return (extra['card_prompt'] as String?) ?? '';
}

const List<String> kSendWhispersEn = [
  'Kept safe for time to guard',
  'The wax is dry; open it another day',
  'Your past self is on the way',
  'Saving how today felt',
  'No need to figure it all out right now',
];
