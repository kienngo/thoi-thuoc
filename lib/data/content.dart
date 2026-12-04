/// Nội dung tiếng Việt của app. Gom về một chỗ để chuyên gia dễ duyệt và sửa.

const hotlineNumber = '18006606';
const hotlineDisplay = '1800 6606';
const hotlineHours = '8h – 22h hằng ngày';
const hotlineOwner =
    'Tổng đài tư vấn cai nghiện thuốc lá miễn phí, Bệnh viện Bạch Mai (Quỹ Phòng, chống tác hại thuốc lá, Bộ Y tế)';

const reasonOptions = [
  'Vì con cái',
  'Vì sức khỏe của tôi',
  'Vì vợ / người yêu',
  'Vì bố mẹ',
  'Để tiết kiệm tiền',
  'Không muốn phụ thuộc vào thuốc',
  'Bác sĩ khuyên',
];

const triggerOptions = [
  'Cà phê buổi sáng',
  'Sau bữa ăn',
  'Đi nhậu, uống bia rượu',
  'Bị mời thuốc',
  'Căng thẳng công việc',
  'Lúc buồn chán, rảnh rỗi',
  'Khi lái xe',
  'Nghỉ giải lao ở chỗ làm',
];

class FtndQuestion {
  final String text;
  final List<String> options;
  final List<int> scores;
  const FtndQuestion(this.text, this.options, this.scores);
}

/// Bộ câu hỏi Fagerström (FTND) về mức độ lệ thuộc nicotine.
const ftndQuestions = [
  FtndQuestion(
    'Sau khi thức dậy bao lâu thì bạn hút điếu đầu tiên?',
    ['Trong vòng 5 phút', '6 – 30 phút', '31 – 60 phút', 'Sau 60 phút'],
    [3, 2, 1, 0],
  ),
  FtndQuestion(
    'Bạn có thấy khó nhịn hút ở nơi cấm hút thuốc (bệnh viện, rạp phim, xe khách…) không?',
    ['Có', 'Không'],
    [1, 0],
  ),
  FtndQuestion(
    'Điếu thuốc nào bạn khó bỏ nhất?',
    ['Điếu đầu tiên buổi sáng', 'Điếu khác'],
    [1, 0],
  ),
  FtndQuestion(
    'Mỗi ngày bạn hút bao nhiêu điếu?',
    ['10 điếu trở xuống', '11 – 20 điếu', '21 – 30 điếu', 'Trên 30 điếu'],
    [0, 1, 2, 3],
  ),
  FtndQuestion(
    'Bạn có hút nhiều hơn vào những giờ đầu tiên sau khi thức dậy không?',
    ['Có', 'Không'],
    [1, 0],
  ),
  FtndQuestion(
    'Khi ốm phải nằm giường gần như cả ngày, bạn có vẫn hút không?',
    ['Có', 'Không'],
    [1, 0],
  ),
];

String ftndLabel(int score) {
  if (score <= 2) return 'Rất thấp';
  if (score <= 4) return 'Thấp';
  if (score == 5) return 'Trung bình';
  if (score <= 7) return 'Cao';
  return 'Rất cao';
}

class Milestone {
  final Duration after;
  final String title;
  final String body;
  const Milestone(this.after, this.title, this.body);
}

/// Các mốc phục hồi theo tờ thông tin của Tổ chức Y tế Thế giới (WHO).
const milestones = [
  Milestone(Duration(minutes: 20), '20 phút',
      'Nhịp tim và huyết áp giảm xuống.'),
  Milestone(Duration(hours: 12), '12 giờ',
      'Nồng độ khí CO trong máu trở về mức bình thường.'),
  Milestone(Duration(days: 14), '2 – 12 tuần',
      'Tuần hoàn máu cải thiện, chức năng phổi tăng lên.'),
  Milestone(Duration(days: 30), '1 – 9 tháng',
      'Ho và khó thở giảm dần.'),
  Milestone(Duration(days: 365), '1 năm',
      'Nguy cơ bệnh mạch vành giảm còn khoảng một nửa so với người hút thuốc.'),
  Milestone(Duration(days: 365 * 5), '5 năm',
      'Nguy cơ đột quỵ giảm xuống ngang người không hút thuốc (sau 5 – 15 năm).'),
  Milestone(Duration(days: 365 * 10), '10 năm',
      'Nguy cơ ung thư phổi giảm còn khoảng một nửa so với người vẫn hút.'),
  Milestone(Duration(days: 365 * 15), '15 năm',
      'Nguy cơ bệnh mạch vành ngang người không hút thuốc.'),
];

const milestoneSource =
    'Nguồn: Tổ chức Y tế Thế giới (WHO), "Lợi ích sức khỏe khi bỏ thuốc lá".';

/// Mốc để gợi ý chia sẻ với người đồng hành.
const shareMilestoneDays = [1, 3, 7, 14, 30, 60, 90, 180, 365];

class Scenario {
  final String id;
  final String title;
  final String intro;
  final List<String> tips;
  final List<String> phrases;
  const Scenario({
    required this.id,
    required this.title,
    required this.intro,
    required this.tips,
    this.phrases = const [],
  });
}

const scenarios = [
  Scenario(
    id: 'offer',
    title: 'Bị mời thuốc',
    intro:
        'Từ chối thuốc không phải là mất lịch sự. Nói ngắn, rõ, và đổi chủ đề luôn.',
    tips: [
      'Nói trước với hội bạn thân là bạn đang bỏ thuốc.',
      'Từ chối một lần dứt khoát dễ hơn từ chối ba lần lưỡng lự.',
      'Cầm sẵn cốc trà, cốc nước trên tay.',
    ],
    phrases: [
      'Em bỏ được mấy hôm rồi, anh ủng hộ em nhé.',
      'Thôi anh ơi, em đang cai, hút một điếu là công cốc.',
      'Em hứa với vợ con rồi, không hút nữa.',
      'Cảm ơn anh, em chuyển sang uống trà rồi.',
      'Bác sĩ cấm em rồi anh ạ.',
    ],
  ),
  Scenario(
    id: 'party',
    title: 'Đi nhậu',
    intro:
        'Rượu bia làm giảm khả năng tự kiểm soát, và bàn nhậu thường có người hút. Đây là lúc dễ hút lại nhất.',
    tips: [
      'Bật "Chế độ đi nhậu" trước khi đi.',
      'Ngồi xa người hút thuốc, gần người không hút.',
      'Đặt giới hạn số cốc trước khi đi và nói với một người bạn.',
      'Khi thèm: ra ngoài đi bộ 3 phút, uống một cốc nước, bấm nút thèm thuốc.',
      'Về sớm hơn mọi khi cũng không sao.',
    ],
    phrases: [
      'Em uống thôi, thuốc thì em bỏ rồi.',
      'Hôm nay em có nhiệm vụ không hút, anh em giúp em nhé.',
    ],
  ),
  Scenario(
    id: 'coffee',
    title: 'Cà phê buổi sáng',
    intro:
        'Cà phê và điếu thuốc thường đi cùng nhau thành phản xạ. Đổi một chút thói quen là phản xạ yếu đi.',
    tips: [
      'Đổi chỗ ngồi hoặc đổi quán trong vài tuần đầu.',
      'Đổi sang trà, hoặc uống cà phê ở nhà.',
      'Cầm điện thoại, bút hoặc kẹo cao su không đường để tay có việc làm.',
      'Uống xong thì đứng dậy đi làm việc khác luôn.',
    ],
  ),
  Scenario(
    id: 'meal',
    title: 'Sau bữa ăn',
    intro: 'Điếu thuốc sau bữa ăn là thói quen, không phải nhu cầu của cơ thể.',
    tips: [
      'Đứng dậy ngay sau khi ăn xong: rửa bát, đi bộ, đánh răng.',
      'Ăn một miếng hoa quả hoặc nhai kẹo cao su không đường.',
      'Trong 2 tuần đầu, tránh ngồi lại bàn ăn quá lâu.',
    ],
  ),
  Scenario(
    id: 'stress',
    title: 'Căng thẳng công việc',
    intro:
        'Nhiều người tin thuốc lá giúp bớt căng thẳng. Thực tế phần lớn cảm giác căng thẳng đó đến từ chính cơn thèm nicotine.',
    tips: [
      'Làm bài thở 1 phút trong app.',
      'Rời bàn làm việc 5 phút, đi lại hoặc uống nước.',
      'Chia việc lớn thành việc nhỏ, làm từng việc một.',
      'Kể với một người bạn tin tưởng thay vì chịu một mình.',
    ],
  ),
  Scenario(
    id: 'tet',
    title: 'Dịp Tết, cưới hỏi, đám giỗ',
    intro:
        'Thuốc lá hay được mời như một phép lịch sự trong các dịp này. Chuẩn bị trước sẽ đỡ bị động.',
    tips: [
      'Chuẩn bị sẵn một câu từ chối, nói với nụ cười.',
      'Nhận thuốc thì cảm ơn và cất đi, không cần châm.',
      'Đi cùng người thân biết bạn đang cai.',
    ],
    phrases: [
      'Cháu cảm ơn bác, cháu bỏ thuốc rồi ạ.',
      'Năm nay em bỏ thuốc, chúc anh năm mới cũng bỏ được nhé.',
    ],
  ),
  Scenario(
    id: 'drive',
    title: 'Khi lái xe',
    intro: 'Lái xe đường dài một mình là lúc tay rảnh và đầu dễ nghĩ đến thuốc.',
    tips: [
      'Để kẹo cao su không đường, hạt hoặc nước trong xe.',
      'Vứt hết thuốc, bật lửa và gạt tàn khỏi xe.',
      'Nghe nhạc, podcast, hoặc gọi điện (dùng tai nghe) cho người thân.',
    ],
  ),
];

/// Việc làm ngay khi thèm thuốc.
const sosActivities = [
  'Thở theo hướng dẫn',
  'Chơi bóp bóng 2 phút',
  'Xem lại lý do của tôi',
  'Uống một cốc nước',
  'Nhắn người đồng hành',
];

/// Gợi ý dành cho người thân.
const companionTips = [
  'Khen những gì người cai đã làm được, dù chỉ là 1 ngày.',
  'Hỏi "Hôm nay thế nào?" thay vì "Có hút không?".',
  'Nếu họ hút lại: không trách, không mỉa mai. Hỏi xem lần sau bạn giúp được gì.',
  'Cùng họ tránh những nơi, những cuộc vui dễ làm họ hút lại trong vài tuần đầu.',
  'Cơn thèm thường qua sau vài phút: rủ họ đi bộ, nói chuyện, làm việc gì đó cùng nhau.',
  'Nếu bạn cũng hút: đừng hút trước mặt họ, và cân nhắc bỏ cùng nhau.',
];

String inviteMessage(String quitDateText) =>
    'Mình đang bắt đầu bỏ thuốc lá từ ngày $quitDateText. '
    'Mình muốn nhờ bạn làm người đồng hành: thỉnh thoảng hỏi thăm, động viên mình, '
    'và nếu mình nhắn lúc đang thèm thuốc thì gọi hoặc nhắn lại cho mình nhé. '
    'Nếu mình lỡ hút lại, đừng trách mình, giúp mình bắt đầu lại là được. Cảm ơn bạn nhiều!';

String cravingMessage(String name) =>
    '${name.isEmpty ? 'Ơi' : name + ' ơi'}, mình đang thèm thuốc quá. '
    'Bạn gọi hoặc nhắn cho mình vài phút được không?';

String milestoneMessage(int days, int money) =>
    'Mình đã không hút thuốc được $days ngày rồi! '
    'Tiết kiệm được khoảng ${formatMoney(money)}. Cảm ơn bạn đã đồng hành cùng mình.';

String formatMoney(int vnd) {
  final s = vnd.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    buf.write(s[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buf.write('.');
  }
  return '${buf.toString()} đ';
}

/// Quy đổi tiền tiết kiệm ra thứ cụ thể.
String moneyEquivalent(int vnd) {
  if (vnd >= 5000000) {
    return 'đủ một chiếc điện thoại tầm trung';
  }
  if (vnd >= 1500000) {
    return 'khoảng ${(vnd / 500000).floor()} buổi đi ăn cả nhà';
  }
  if (vnd >= 200000) {
    return 'khoảng ${(vnd / 50000).floor()} bát phở';
  }
  if (vnd >= 30000) {
    return 'khoảng ${(vnd / 30000).floor()} cốc cà phê';
  }
  return 'mỗi ngày một ít, sẽ thành nhiều';
}

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
