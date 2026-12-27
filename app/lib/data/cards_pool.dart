class PromptCard {
  final String id;
  final String title;
  final String prompt;
  final String emoji;
  final int color; // 卡片主题色 ARGB

  const PromptCard({
    required this.id,
    required this.title,
    required this.prompt,
    required this.emoji,
    required this.color,
  });
}

/// 30 张随机灵感卡片：不写也行，顺着聊两句更好
const List<PromptCard> kPromptCards = [
  PromptCard(id: 'movie', title: '今日片名', prompt: '如果今天是一部电影，你会给它起个什么片名？（不起名也行，就当抽了张海报）', emoji: '🎬', color: 0xFFC9795B),
  PromptCard(id: 'tiny_light', title: '微小的光', prompt: '今天有没有一个不到三秒、却让你觉得「还不错」的小瞬间？', emoji: '✨', color: 0xFFD3A053),
  PromptCard(id: 'ear', title: '耳朵先知道', prompt: '此刻你耳边是什么声音？空调声、雨声、还是楼下隐隐约约的人声？', emoji: '🎧', color: 0xFF7B95B5),
  PromptCard(id: 'smell', title: '奇怪的味道', prompt: '今天有没有闻到一种让你停下脚步、或者突然想起某个地方的味道？', emoji: '🌿', color: 0xFF7FA285),
  PromptCard(id: 'cup', title: '给手边的小东西写句话', prompt: '看看手边离你最近的一件小东西（杯子、充电线、笔），给它写句悄悄话。', emoji: '☕', color: 0xFFB68663),
  PromptCard(id: 'forgive', title: '无条件原谅卡', prompt: '今天有哪件事没做好？把它写在这里，或者干脆不写——今天先不责怪自己。', emoji: '🫂', color: 0xFFCE8E8A),
  PromptCard(id: 'useless_beauty', title: '无用之美', prompt: '记录一个今天看到的「完全没用、但就是很好看/很可爱」的东西。', emoji: '🌷', color: 0xFFD28C9C),
  PromptCard(id: 'secret_code', title: '未来的暗号', prompt: '给将来拆开这封信的自己留一个暗号、一句口头禅，或者只有你们懂的梗。', emoji: '🔑', color: 0xFF8E7EB8),
  PromptCard(id: 'sky', title: '抬头看一眼', prompt: '现在抬头看一眼窗外或天花板。如果没有窗，就想象一下此刻外面的天是什么颜色。', emoji: '☁️', color: 0xFF7BA7CC),
  PromptCard(id: 'hungry', title: '今天喂饱自己了吗', prompt: '今天吃到最好吃的一口是什么？如果还没吃，最想来一口什么？', emoji: '🍊', color: 0xFFD99652),
  PromptCard(id: 'shoulder', title: '拍拍肩', prompt: '写一句你此刻最想听到别人对你说的、不带任何建议的安慰话。', emoji: '🤍', color: 0xFFB5A493),
  PromptCard(id: 'color', title: '给心情选个颜色', prompt: '今天的心情如果涂成一块颜色，会是什么色？奶白、灰蓝、橘红还是别的？', emoji: '🎨', color: 0xFFC47F6E),
  PromptCard(id: 'stranger', title: '路过的陌生人', prompt: '今天有没有瞥见过一个有趣的陌生人？他穿了什么，在做什么？', emoji: '🚶', color: 0xFF8A9B88),
  PromptCard(id: 'body', title: '身体想说的话', prompt: '肩膀酸不酸？眼睛累不累？替你的身体跟它说一句「辛苦啦」，或者替它提个要求。', emoji: '🍵', color: 0xFF89A68F),
  PromptCard(id: 'old_song', title: '忽然想起的一首歌', prompt: '今天脑子里有没有自动循环起哪句歌词、哪段旋律？哪怕只记得半句。', emoji: '🎵', color: 0xFF8C88B8),
  PromptCard(id: 'tomorrow', title: '明天最小的盼头', prompt: '给明天安排一个最小最小的盼头（比如一杯热豆浆、晒十分钟太阳），或者什么都不安排。', emoji: '🌅', color: 0xFFD89B6A),
  PromptCard(id: 'delete_day', title: '撤回键', prompt: '如果今天可以撤回十分钟，你想撤回哪一段？（不想撤回也很棒）', emoji: '⏪', color: 0xFF8D9EAE),
  PromptCard(id: 'rain_jar', title: '收藏一个声音', prompt: '如果能把今天的一种声音装进玻璃罐留给以后听，你想装哪一种？', emoji: '🫙', color: 0xFF7FA6AE),
  PromptCard(id: 'high_five', title: '小小得意一下', prompt: '今天有没有一件「别人可能觉得没啥，但我自己做得挺漂亮」的小事？没有也可以硬编一件。', emoji: '🙌', color: 0xFFD28B5C),
  PromptCard(id: 'wind_postcard', title: '风的明信片', prompt: '不用写字。今天抽到的这张卡本身，就是你寄给未来的一张小小明信片。', emoji: '🎐', color: 0xFF87A8B8),
  PromptCard(id: 'dream_frag', title: '梦的边角料', prompt: '昨晚做梦了吗？还记得哪怕一个模糊的画面、一种感觉吗？忘了就写「昨晚睡得很沉」。', emoji: '🌙', color: 0xFF7D7FA8),
  PromptCard(id: 'lucky', title: '今日好运券', prompt: '在信里存一张「未来可使用的好运券」：凭此信可兑换一次放空、一顿好吃的或一场好觉。', emoji: '🎟️', color: 0xFFD39175),
  PromptCard(id: 'question', title: '问未来的你一个问题', prompt: '随便问将来的自己一个问题。不用是正经问题，问「你后来还爱吃那家店吗」就很好。', emoji: '💌', color: 0xFFC2756B),
  PromptCard(id: 'cloud_zoo', title: '今天的云像什么', prompt: '今天看到的云、树影、墙皮裂纹，有没有像什么奇奇怪怪的东西？', emoji: '🦊', color: 0xFF8EA4BD),
  PromptCard(id: 'nothing', title: '今天无事发生', prompt: '如果今天平平淡淡什么都没发生，那就大大方方写下「今天无事发生」，平安就是好事。', emoji: '🍃', color: 0xFF9AAF8E),
  PromptCard(id: 'warm_hand', title: '手心温度', prompt: '此刻你的手是暖的还是凉的？手心里拿着什么？随便记一笔就好。', emoji: '✋', color: 0xFFCB937E),
  PromptCard(id: 'silly_joke', title: '烂梗收容所', prompt: '今天听到或想到什么冷笑话、烂梗、无厘头的话了吗？收容在这里。', emoji: '🦆', color: 0xFFD4AA63),
  PromptCard(id: 'quiet_corner', title: '一个安全角落', prompt: '今天有没有哪个地方让你觉得待着很安心（床角、车里、某家店角落）？', emoji: '🛋️', color: 0xFFAD8D74),
  PromptCard(id: 'wish_random', title: '随机许个小愿', prompt: '不为了实现的愿望，随便替自己许一个小小的心愿吧。', emoji: '🌠', color: 0xFF8E8AB8),
  PromptCard(id: 'photo_only', title: '一张照片就够了', prompt: '今天不用组织语言。随手拍一张你眼前看到的东西贴进这封信，就算交代今天了。', emoji: '📷', color: 0xFFB38D73),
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
