# 토익 연습 문제 원고 — 모두 새로 쓴 것(책·기출 문장 없음). tools/build_exam.py 가 assets/data/exam/toeic.json 을 만든다.
# 정답은 항상 첫 보기에 쓴다 — 도구가 문항 id 로 보기 순서를 섞는다(해설에 (A)(B) 를 쓰지 말 것). fixed=True 는 섞지 않음(answer 를 직접).
S = []
def Q(tag, q, options, ko, quote=None, fixed=False, answer=0):
    d = dict(tag=tag, q=q, options=options, ko=ko, answer=answer)
    if quote: d['quote'] = quote
    if fixed: d['fixed'] = True
    return d
def B(title, *rows):  # Part 5 묶음
    S.append(dict(part='p5', title=title, qs=[Q('blank', q, o, ko) for q, o, ko in rows]))

B('문법 1 — 접속사·관계사·연결',
  ('The facilities manager has not decided _____ the lobby renovation will begin in March or April.', ['whether', 'that', 'what', 'because'], '「3월에 시작할지 4월에 시작할지」 — 둘 중 하나를 묻는 명사절이라 whether. that 은 정해진 사실에 쓴다.'),
  ('_____ the elevator was out of service, visitors were asked to use the stairs.', ['Because', 'Because of', 'Due to', 'During'], '뒤에 주어(the elevator)와 동사(was)가 있으니 접속사 Because. 나머지는 전치사라 명사만 온다.'),
  ('The new scheduling software is not only easy to use _____ compatible with all mobile devices.', ['but also', 'and also', 'either', 'nor'], 'not only A but also B = A 뿐 아니라 B 도. 짝을 보고 고른다.'),
  ('Ms. Harlan, _____ team designed the packaging, will present at the trade fair.', ['whose', 'who', 'which', 'that'], '「하런 씨의 팀」 — 빈칸 뒤 명사 team 의 주인을 나타내니 소유격 whose.'),
  ('The venue can seat only 300 people; _____, registration will close once that number is reached.', ['therefore', 'however', 'otherwise', 'nevertheless'], '자리가 300석뿐이다 → 그러므로 마감한다. 원인과 결과를 잇는 therefore.'),
  ('Of the two job candidates, one has sales experience and _____ has a background in finance.', ['the other', 'another', 'others', 'each other'], '둘 중 하나가 one 이면 남은 하나는 the other.'),
)
B('문법 2 — 명사·부사·전치사·형용사',
  ('Refunds are normally issued _____ five business days of receiving the returned item.', ['within', 'until', 'by', 'since'], '「5영업일 안에」 — 기간 안을 나타내는 within. by 는 시점(by Friday)에 쓴다.'),
  ('The consultant provided useful _____ on reducing shipping costs.', ['advice', 'advices', 'advise', 'adviser'], 'advice 는 셀 수 없는 명사라 s 를 붙이지 않는다. advise 는 동사, adviser 는 사람이라 관사가 필요하다.'),
  ('The printer on the second floor has _____ not been repaired.', ['still', 'yet', 'already', 'hardly'], 'have still not p.p. = 아직도 ~하지 않았다. yet 은 not 뒤(has not yet been)에 온다.'),
  ("The committee was _____ of the volunteers' efforts to finish the project early.", ['appreciative', 'appreciable', 'appreciated', 'appreciating'], 'be appreciative of = ~에 고마워하다. appreciable 은 「상당한」이라는 다른 뜻이다.'),
  ("Analysts found the company's third-quarter results _____.", ['surprising', 'surprised', 'surprise', 'surprisingly'], '실적은 놀라움을 주는 쪽이라 surprising. 놀란 사람은 surprised.'),
  ('Seldom _____ the warehouse received so many orders in a single day.', ['has', 'is', 'does', 'have'], '부정어 Seldom 이 앞에 오면 「조동사 + 주어」로 뒤집힌다. received 와 짝이 되고 주어가 단수라 has.'),
)
B('문법 3 — 동사',
  ('The company plans _____ a second distribution center next spring.', ['to open', 'opening', 'open', 'opened'], 'plan 뒤에는 to 부정사가 온다.'),
  ('Customers can avoid _____ in line by checking in online.', ['waiting', 'to wait', 'wait', 'waited'], 'avoid 뒤에는 동명사(-ing)가 온다.'),
  ('All employees _____ to the downtown office will receive a parking permit.', ['assigned', 'assigning', 'assign', 'assigns'], '「시내 사무실로 배정된」 직원 — 배정받는 쪽이라 과거분사. 문장의 동사는 will receive 하나다.'),
  ('More than eighty managers _____ the leadership workshop last Thursday.', ['attended', 'participated', 'arrived', 'registered'], '목적어를 바로 받는 동사는 attended 뿐이다. 나머지는 in·at·for 가 필요하다.'),
  ('The updated safety guidelines _____ to all warehouse staff yesterday.', ['were distributed', 'distributed', 'have distributed', 'are distributing'], '지침은 나누어지는 쪽이라 수동태, yesterday 가 있어 과거형 were distributed.'),
  ('Mr. Okada _____ the Singapore office since it opened three years ago.', ['has managed', 'manages', 'managed', 'will manage'], 'since(~부터 지금까지)가 있으면 현재완료.'),
)
B('어휘 1 — 품사와 전치사',
  ('The marketing team responded _____ to the sudden change in the event schedule.', ['quickly', 'quick', 'quickness', 'quicker'], '동사 responded 를 꾸미는 자리라 부사.'),
  ('Thanks to its convenient _____, the hotel is popular with business travelers.', ['location', 'locate', 'located', 'locally'], '형용사 convenient 가 꾸미는 자리라 명사.'),
  ('Applicants must provide a _____ copy of their professional license.', ['valid', 'validity', 'validate', 'validly'], '명사 copy 를 꾸미는 자리라 형용사.'),
  ('Visitors must be accompanied _____ a staff member at all times.', ['by', 'to', 'from', 'at'], 'be accompanied by = ~와 동행하다.'),
  ('The cafeteria will remain closed _____ further notice.', ['until', 'by', 'within', 'since'], 'until further notice = 따로 알릴 때까지. 통째로 외운다.'),
  ('_____ addition to a base salary, sales staff receive monthly bonuses.', ['In', 'With', 'On', 'By'], 'in addition to = ~에 더하여.'),
)
B('어휘 2 — 뜻으로 고르기',
  ('To _____ for the discount, members must spend at least fifty dollars.', ['qualify', 'achieve', 'deserve', 'satisfy'], 'qualify for = ~을 받을 자격이 되다. 나머지는 for 없이 목적어를 받는다.'),
  ('The technician will _____ a routine inspection of the heating system on Monday.', ['conduct', 'behave', 'result', 'arrive'], 'conduct an inspection = 점검을 하다.'),
  ('Please _____ the enclosed form and return it by mail.', ['complete', 'participate', 'comply', 'arrive'], 'complete a form = 양식을 빠짐없이 적다.'),
  ('Because of high _____, the store has extended its weekend hours.', ['demand', 'permission', 'destination', 'intention'], 'high demand = 많은 수요. 찾는 사람이 많아서 시간을 늘렸다.'),
  ('The museum offers _____ admission to children under six.', ['complimentary', 'approximate', 'adjacent', 'reluctant'], 'complimentary = 무료의.'),
  ('The two buildings are _____ identical in height, differing by only one meter.', ['nearly', 'recently', 'cautiously', 'promptly'], '1미터 차이뿐이니 「거의」 같다 — nearly.'),
)

def P(part, title, docs, *qs): S.append(dict(part=part, title=title, docs=docs, qs=list(qs)))
def D(kind, title='', body='', meta=None, lines=None, table=None):
    d = dict(kind=kind)
    if title: d['title'] = title
    if meta: d['meta'] = meta
    if body: d['body'] = body
    if lines: d['lines'] = [dict(who=w, time=t, text=x) for w, t, x in lines]
    if table: d['table'] = dict(cols=table[0], rows=table[1:])
    return d

P('p6', '이메일 — 주차장 공사', [D('email', body='''Dear tenants,

The parking garage will be closed for cleaning and repainting from August 3 to August 5. During this time, vehicles (1) _____ on the premises. We have arranged for tenants to use the public lot on Fenton Street at no (2) _____. To enter the lot, simply show your building access card. (3) _____

We expect the work to be finished on schedule. (4) _____, heavy rain could cause a short delay. If that happens, we will notify you by e-mail.

Building Management''', meta=['To: All tenants', 'Subject: Parking garage maintenance'])],
  Q('grammar', '(1)', ['may not be left', 'may not leave', 'have not left', 'were not left'], '차는 「놓이는」 쪽이라 수동태이고, 공사 기간의 규칙을 알리니 may not be left(두면 안 된다).'),
  Q('vocab', '(2)', ['charge', 'price', 'value', 'budget'], 'at no charge = 무료로.'),
  Q('sentence', '(3)', ['The attendant will then direct you to an open space.', 'The paint will be available in several colors.', 'Your application has been forwarded to the owner.', 'Former tenants should return their keys.'], '바로 앞이 「출입 카드를 보여 주라」이니, 그다음 일(직원이 빈자리로 안내)이 이어진다. then 이 단서.'),
  Q('grammar', '(4)', ['However', 'Therefore', 'For example', 'Similarly'], '「제때 끝날 것이다」 ↔ 「비가 오면 늦어질 수 있다」 — 반대되는 내용이라 However.'))

P('p6', '공지 — 도서관 예약', [D('notice', 'Study Room Reservations', '''Beginning October 1, visitors will be able to reserve study rooms through our Web site. (1) _____, rooms could be booked only at the front desk. The new system lets you see (2) _____ rooms are open at any time of day.

Each reservation is limited to two hours. (3) _____ This policy gives everyone a fair chance to use the space. We hope the change makes your visit more (4) _____.''')],
  Q('vocab', '(1)', ['Previously', 'Eventually', 'Consequently', 'Meanwhile'], '뒤에 could be booked only(전에는 ~만 됐다)가 오니 「이전에는」.'),
  Q('grammar', '(2)', ['which', 'whose', 'that', 'where'], '「어느 방이 비었는지」 — 명사 rooms 앞에서 「어느」를 뜻하는 which.'),
  Q('sentence', '(3)', ['Groups that need more time may extend their booking if no one is waiting.', 'The library was founded nearly eighty years ago.', 'Borrowed books can be returned at any branch.', 'Our Web site also lists job openings.'], '앞은 「한 번에 2시간」, 뒤는 「이 규칙은 모두에게 공평하다」. 이용 시간 이야기를 이어 가는 문장이 맞다.'),
  Q('grammar', '(4)', ['convenient', 'convenience', 'conveniently', 'conveniences'], 'make + 목적어(your visit) + 형용사 = ~을 …하게 만들다.'))

P('p7', '문자 메시지 — 안내 책자', [D('text_chain', lines=[
  ('Dana Cole', '9:12 A.M.', "Hi, Marcus. I'm at the print shop to pick up the brochures for tomorrow's trade fair, but they've printed only 200."),
  ('Marcus Webb', '9:14 A.M.', 'We ordered 500. What happened?'),
  ('Dana Cole', '9:15 A.M.', 'A machine broke down last night. They say the rest will be ready by 4 P.M.'),
  ('Marcus Webb', '9:17 A.M.', "That's cutting it close. The van leaves for the convention center at 4:30."),
  ('Dana Cole', '9:18 A.M.', 'I could wait here and take them straight to the venue in my own car.'),
  ('Marcus Webb', '9:19 A.M.', "That would work. I'll let Lena at the booth know to expect you.")])],
  Q('detail', 'What problem does Ms. Cole mention?', ['An order is incomplete.', 'A van has broken down.', 'A brochure contains an error.', 'A trade fair has been postponed.'], '500부를 주문했는데 200부만 나왔다. 고장 난 것은 밴이 아니라 인쇄기다.'),
  Q('intent', 'At 9:17 A.M., what does Mr. Webb most likely mean?', ['There will be little time before the van leaves.', 'The printing costs are nearly over budget.', 'The print shop is near the convention center.', 'Some brochures should be trimmed to a smaller size.'], '4시에 나오고 밴은 4시 30분에 떠난다 — 시간이 빠듯하다는 뜻. 바로 뒤 문장이 단서다.', quote="That's cutting it close."))

P('p7', '온라인 채팅 — 발표 앞당기기', [D('chat', lines=[
  ('Priya Nand', '1:02 P.M.', 'Hi, everyone. Our client at Halden Foods has asked to move the presentation from Thursday to Wednesday at 10. Can we be ready?'),
  ('Tom Reyes', '1:04 P.M.', 'My slides are nearly finished. I just need the final sales figures.'),
  ('Julia Brandt', '1:05 P.M.', "I'll have those by the end of today. The regional offices sent in their numbers this morning."),
  ('Priya Nand', '1:07 P.M.', 'Great. What about the product samples?'),
  ('Tom Reyes', '1:08 P.M.', "That's another story. The courier is scheduled to deliver them Wednesday afternoon."),
  ('Julia Brandt', '1:10 P.M.', 'The warehouse is only forty minutes away. I can drive over tomorrow and pick them up myself.'),
  ('Priya Nand', '1:11 P.M.', "Thank you, Julia. Then I'll tell the client that Wednesday works. Let's do a practice run tomorrow at 4 in Room 6."),
  ('Tom Reyes', '1:12 P.M.', "I'll book the room.")])],
  Q('main', 'Why did Ms. Nand start the discussion?', ['To find out whether an earlier meeting is possible', 'To introduce a new client', 'To request a larger budget', 'To assign a new sales region'], '고객이 목요일 발표를 수요일로 옮기자고 했고, 준비가 되는지 물었다.'),
  Q('detail', 'What will Ms. Brandt provide today?', ['Sales data', 'Product samples', 'A room key', 'A delivery address'], '톰이 필요한 final sales figures 를 오늘 안에 주겠다고 했다. 샘플은 내일 가지러 간다.'),
  Q('intent', 'At 1:08 P.M., what does Mr. Reyes most likely mean?', ['The samples will not arrive in time.', 'He wants to discuss a different client.', 'The samples have already been used.', 'He has changed the content of his slides.'], '발표는 수요일 오전 10시, 배송은 수요일 오후 — 「그건 이야기가 다르다」는 제때 못 온다는 뜻.', quote="That's another story."),
  Q('infer', 'What will most likely happen tomorrow afternoon?', ['The team will rehearse a presentation.', 'A client will visit the warehouse.', 'A courier will deliver samples.', 'Regional offices will send their numbers.'], 'practice run = 연습. 내일 4시에 6번 방에서 한다.'))

P('p7', '기사 — 빵집 2호점', [D('article', 'Local Bakery to Open Second Shop', '''MILLFORD (May 14)—Hearth & Grain, a family-run bakery that has served Millford for eleven years, will open a second shop on Canal Street this July. — [1] — Owner Nadia Perrin says the decision came after customers from the north side of town repeatedly asked for a closer location. — [2] —

The new shop will occupy a former post office that has been empty for several years. "We fell in love with the high ceilings and the big front windows," Ms. Perrin said. — [3] — The building required new wiring and plumbing, however, and the work took longer than planned.

Ms. Perrin expects to hire twelve people, most of them from the neighborhood. — [4] — Those interested can apply in person at the original shop on Elm Street through June 10.''')],
  Q('main', 'What is the purpose of the article?', ["To report a business's expansion", 'To advertise a property for rent', 'To review a new restaurant', 'To announce the closing of a post office'], '첫 문장: 2호점을 연다. 글의 목적은 대개 첫 문단에 있다.'),
  Q('detail', 'What is indicated about the building on Canal Street?', ['It needed repair work.', 'It was built eleven years ago.', 'It is smaller than the shop on Elm Street.', 'It is still used by the post office.'], '전기 배선과 배관을 새로 해야 했다. 11년은 빵집이 영업한 기간이다.'),
  Q('synonym', 'The word "original" in the last paragraph is closest in meaning to', ['first', 'creative', 'unusual', 'genuine'], '2호점과 견주어 「원래 있던 첫」 가게라는 뜻으로 쓰였다. 낱말 뜻이 아니라 문장 속 뜻을 고른다.', quote='at the original shop on Elm Street'),
  Q('insert', 'In which of the positions marked [1], [2], [3], and [4] does the following sentence best belong?', ['[1]', '[2]', '[3]', '[4]'], 'all new staff 가 나오니 직원을 뽑는다는 이야기 바로 뒤, 지원 방법 앞이 맞다.', quote='No baking experience is necessary, since all new staff will be trained on-site.', fixed=True, answer=3))

P('p7', '이중 지문 — 회의실 빌리기', [
  D('ad', 'Brightside Meeting Rooms', '''All rooms include Wi-Fi and a projector. Coffee service is available for an additional fee. Bookings made at least 30 days in advance receive a 10 percent discount. Payments cannot be refunded for cancellations made less than 7 days before an event.''',
    table=[['Room', 'Capacity', 'Rate per day'], ['Maple Room', 'Up to 10', '$90'], ['Cedar Room', 'Up to 25', '$160'], ['Birch Room', 'Up to 40', '$230'], ['Oak Hall', 'Up to 120', '$480']]),
  D('email', body='''Hello,

I would like to reserve a room for a one-day training session on April 20. We expect 32 participants. They will be working in small groups, so could the tables be arranged in circles rather than in rows? We would also like coffee to be served at 10 A.M.

Please send the invoice to our accounting department, which will need it before the end of this month. I attended an event at your facility last year and was impressed by how helpful your staff were.

Owen Tate''', meta=['To: Brightside Meeting Rooms', 'From: Owen Tate', 'Date: March 2', 'Subject: Room for April 20'])],
  Q('detail', 'According to the advertisement, what is included with every room?', ['Use of a projector', 'Coffee service', 'A parking space', 'Printed materials'], '모든 방에 와이파이와 프로젝터. 커피는 돈을 더 낸다.'),
  Q('cross', 'Which room will Mr. Tate most likely reserve?', ['Birch Room', 'Maple Room', 'Cedar Room', 'Oak Hall'], '이메일의 32명 + 광고의 정원 — 25명 방은 작고 40명 방이면 맞다. 두 글을 함께 봐야 한다.'),
  Q('cross', "What is suggested about Mr. Tate's reservation?", ['It qualifies for a discount.', 'It cannot be canceled.', 'It includes free coffee.', 'It must be paid for in cash.'], '3월 2일에 4월 20일 방을 잡으니 30일보다 이르다 → 10% 할인.'),
  Q('detail', 'What does Mr. Tate ask Brightside to do?', ['Set up tables in a certain way', 'Provide group instructors', 'Lower the daily rate', 'Stay open later than usual'], '줄이 아니라 둥글게 놓아 달라고 했다.'),
  Q('infer', 'What is indicated about Mr. Tate?', ['He has visited the facility before.', 'He works in an accounting department.', 'He is a professional event planner.', 'He recently hired 32 employees.'], '지난해 그곳 행사에 참석했다고 적었다.'))

P('p7', '삼중 지문 — 걷기 투어', [
  D('web', 'Harborview Walking Tours', 'Each tour lasts about two hours and costs $18 per person. Groups of eight or more pay $15 per person. Tours are held rain or shine, so please dress for the weather.',
    table=[['Tour', 'Guide', 'Day and time'], ['Old Market', 'Tomas', 'Saturday, 9:00 A.M.'], ['Lighthouse Path', 'Ingrid', 'Saturday, 2:00 P.M.'], ['Garden District', 'Felix', 'Sunday, 10:00 A.M.'], ['Street Art', 'Marguerite', 'Sunday, 3:00 P.M.']]),
  D('email', body='''Dear Ms. Dunn,

Thank you for booking places for your group of ten on this Saturday's morning tour. Unfortunately, your guide has a family commitment that day, so Ingrid will lead both of Saturday's tours. The route and the starting time will not change. Please meet in front of the clock tower ten minutes early.

Harborview Walking Tours''', meta=['To: Colette Dunn', 'From: Harborview Walking Tours', 'Date: June 11', 'Subject: Your booking']),
  D('review', 'Customer review — Colette Dunn, June 16', 'Last weekend I brought my coworkers on a tour. It rained the entire time, but our guide kept everyone smiling and had a story about every stall and shop. My one complaint is that we had trouble hearing her near the busy fountain; a small microphone would help. I would gladly book again.')],
  Q('main', 'What is the purpose of the e-mail?', ['To announce a change of guide', 'To confirm a cancellation', 'To change a meeting time', 'To request a payment'], '원래 안내자에게 일이 생겨 잉그리드가 대신한다. 길과 시간은 그대로다.'),
  Q('cross', "How much did each person in Ms. Dunn's group most likely pay?", ['$15', '$9', '$18', '$20'], '이메일의 10명 + 안내의 「8명 이상은 1인 15달러」.'),
  Q('cross', "Which tour did Ms. Dunn's group take?", ['Old Market', 'Lighthouse Path', 'Garden District', 'Street Art'], '이메일의 토요일 아침 투어를 표에서 찾으면 Old Market.'),
  Q('detail', 'What does Ms. Dunn suggest in her review?', ['Using sound equipment', 'Choosing a shorter route', 'Moving the tour indoors', 'Adding more guides'], '작은 마이크가 있으면 좋겠다고 했다.'),
  Q('synonym', 'In the review, the word "complaint" is closest in meaning to', ['criticism', 'illness', 'request for payment', 'legal case'], '「아쉬운 점 하나」 — 여기서는 불만·지적이라는 뜻.', quote='My one complaint is that we had trouble hearing her'))

# ── 듣기(기기 음성) ── 화자: W 여, M 남, M1·M2 남(높낮이 다르게), W2 여
def L2(title, who, q, options, ko, qko):
    S.append(dict(part='lc2', title=title, turns=[dict(s=who, en=q, ko=qko)], qs=[dict(tag='response', q='', options=[o for o, _ in options], optionsKo=[k for _, k in options], ko=ko, answer=0)]))
L2('질문 1', 'M', 'When will the new office chairs arrive?', [('Sometime next week, I think.', '다음 주쯤일 거예요.'), ('In the storage room.', '창고에요.'), ("They're very comfortable.", '아주 편해요.')], 'When(언제)을 물었으니 때로 답한 것. 두 번째는 Where 의 답이다.', '새 사무실 의자는 언제 오나요?')
L2('질문 2', 'W', 'Where should I put these boxes?', [("Didn't Karen leave a note on the door?", '캐런이 문에 쪽지를 남기지 않았어요?'), ('At two o\'clock.', '두 시에요.'), ('Yes, I bought three.', '네, 세 개 샀어요.')], '장소를 바로 말하지 않고 「쪽지에 적혀 있을 것」이라고 돌려 답했다. 요즘 자주 나오는 꼴이다.', '이 상자들을 어디에 둘까요?')
L2('질문 3', 'M', 'Could you look over my report before lunch?', [("I'm about to leave for a meeting.", '지금 막 회의에 가려던 참이에요.'), ("It's on the lunch menu.", '점심 메뉴에 있어요.'), ('The reporter called earlier.', '기자가 아까 전화했어요.')], '못 한다는 말을 이유로 대신했다. lunch·report 처럼 같은 소리가 들리는 보기는 함정.', '점심 전에 제 보고서를 좀 봐 주실래요?')
L2('질문 4', 'W', "Isn't the workshop supposed to start at nine?", [("The speaker's flight was delayed.", '강연자의 비행기가 늦어졌어요.'), ('At the community center.', '주민 센터에서요.'), ('I bought a new watch.', '새 시계를 샀어요.')], '「9시 시작 아니었나요?」 → 늦어지는 까닭으로 답했다.', '워크숍은 9시에 시작하기로 하지 않았나요?')
L2('질문 5', 'M', 'Would you rather drive or take the train to the conference?', [('Parking there is really expensive.', '거기는 주차비가 정말 비싸요.'), ('Yes, it was a great conference.', '네, 좋은 학회였어요.'), ('The training lasts two days.', '교육은 이틀이에요.')], '주차가 비싸다 = 기차를 타겠다. 둘 중 고르는 질문에는 Yes 로 답하지 않는다.', '학회에 차로 갈래요, 기차로 갈래요?')
L2('질문 6', 'W', "I can't get this projector to work.", [('Have you checked the cable?', '선은 확인해 보셨어요?'), ("It's a long-term project.", '장기 프로젝트예요.'), ('I work on the third floor.', '저는 3층에서 일해요.')], '질문이 아닌 말에는 해결 방법을 되묻는 답이 자연스럽다.', '이 프로젝터가 안 켜져요.')

def L(part, title, turns, *qs, graphic=None):
    d = dict(part=part, title=title, turns=[dict(s=a, en=b, ko=c) for a, b, c in turns], qs=list(qs))
    if graphic: d['graphic'] = dict(cols=graphic[0], rows=graphic[1:])
    S.append(d)
L('lc3', '3인 대화 — 사무실 난방', [
  ('W', 'Hi, Eric. Hi, Daniel. Do you have a minute? The heating in our office has stopped working again.', '에릭, 대니얼, 잠깐 시간 있어요? 우리 사무실 난방이 또 멈췄어요.'),
  ('M1', 'Again? We had it repaired just last month.', '또요? 바로 지난달에 고쳤는데요.'),
  ('M2', 'I noticed it was cold this morning. Should we call the same repair company?', '아침에 춥다 싶었어요. 같은 수리 업체를 부를까요?'),
  ('W', "I'd rather try a different one. Last time, they came two days late.", '다른 데로 해 보고 싶어요. 지난번에 이틀이나 늦게 왔잖아요.'),
  ('M1', "My sister manages a hotel, and she's very happy with the company they use.", '제 누나가 호텔을 운영하는데, 거기서 쓰는 업체가 아주 좋대요.'),
  ('M2', 'Could you get their number, Eric? We have clients visiting tomorrow.', '에릭, 그 번호 좀 알아봐 줄래요? 내일 고객이 오거든요.'),
  ('M1', "Sure. I'll call her right now.", '그럼요. 지금 바로 전화할게요.')],
  Q('main', 'What problem are the speakers discussing?', ['A heating system is not working.', 'An office is too small.', 'A client has canceled a visit.', 'A hotel is fully booked.'], '첫마디에 난방이 또 멈췄다고 했다.'),
  Q('detail', 'Why does the woman want to use a different company?', ['The previous one arrived late.', 'The previous one charged too much.', 'The previous one damaged some furniture.', 'The previous one has gone out of business.'], '지난번에 이틀 늦게 왔다.'),
  Q('next', 'What will Eric most likely do next?', ['Call a family member', 'Contact a client', 'Check the heating system', 'Reserve a hotel room'], '누나에게 지금 전화하겠다고 했다. 3인 대화는 이름을 불러 사람을 가려 준다.'))
L('lc3', '시각 자료 — 기차 시간', [
  ('M', 'Excuse me. I missed the one-fifteen express to Weston. When does the next train leave?', '실례합니다. 1시 15분 웨스턴행 급행을 놓쳤어요. 다음 기차는 언제 떠나요?'),
  ('W', "The next one is a local, but it makes eleven stops. If you're in a hurry, I'd wait for the next express.", '다음은 완행인데 열한 번 서요. 급하시면 다음 급행을 기다리세요.'),
  ('M', "I have a job interview at three-thirty, so I'll take the express.", '3시 반에 면접이 있으니 급행을 탈게요.'),
  ('W', "Good idea. It'll get you there before three. And your ticket is still valid, so you don't need to buy a new one.", '좋아요. 3시 전에 도착할 거예요. 표도 아직 쓸 수 있으니 새로 안 사셔도 돼요.'),
  ('M', "That's a relief. Is there somewhere I can get a sandwich while I wait?", '다행이네요. 기다리는 동안 샌드위치 살 데가 있나요?'),
  ('W', "There's a café just past the main entrance.", '정문을 지나면 바로 카페가 있어요.')],
  Q('detail', 'Why is the man going to Weston?', ['For an interview', 'For a vacation', 'For a sales meeting', 'For a medical appointment'], '3시 반에 면접이 있다.'),
  Q('graphic', 'Look at the graphic. Which platform will the man most likely go to?', ['Platform 2', 'Platform 3', 'Platform 5', 'Platform 6'], '1시 15분 급행은 놓쳤으니 다음 급행인 2시 5분 차 — 2번 승강장. 들은 것과 표를 맞춰 본다.'),
  Q('detail', "What does the woman say about the man's ticket?", ['It can still be used.', 'It must be exchanged.', 'It includes a meal.', 'It is for a local train.'], 'still valid = 아직 쓸 수 있다.'),
  graphic=[['Train', 'Departs', 'Platform'], ['Express', '1:15', '3'], ['Local', '1:40', '5'], ['Express', '2:05', '2'], ['Local', '2:30', '6']])
L('lc3', '의도 파악 — 진열창', [
  ('W', "Raj, how's the window display coming along?", '라지, 진열창은 어떻게 되어 가요?'),
  ('M', 'I finished it this morning. I used the new autumn jackets, as you suggested.', '오늘 아침에 끝냈어요. 말씀하신 대로 새 가을 재킷을 썼어요.'),
  ('W', 'I saw it on my way in. Three people had stopped to take pictures.', '들어오면서 봤어요. 세 사람이 멈춰서 사진을 찍고 있던데요.'),
  ('M', "Really? I wasn't sure about the lighting.", '정말요? 조명이 괜찮은지 자신이 없었어요.'),
  ('W', "I wouldn't change a thing. In fact, could you do the display for our Baker Street store, too?", '하나도 안 바꿔도 돼요. 베이커 거리 매장 진열도 해 줄 수 있어요?'),
  ('M', "I'd love to. When would you need it?", '좋죠. 언제까지 필요하세요?'),
  ('W', "By Friday, if possible. I'll ask the manager there to send you photos of the space.", '되면 금요일까지요. 그쪽 매니저에게 자리 사진을 보내 달라고 할게요.')],
  Q('detail', 'Where do the speakers most likely work?', ['At a clothing store', 'At a photography studio', 'At a lighting company', 'At a travel agency'], '가을 재킷을 진열창에 걸었다.'),
  Q('intent', 'What does the woman imply when she says, "I wouldn\'t change a thing"?', ["She is pleased with the man's work.", 'She does not want to buy new lights.', 'She disagrees with a suggestion.', 'She is worried about the cost.'], '조명이 걱정된다는 말에 「손댈 데가 없다」 — 마음에 든다는 뜻.'),
  Q('next', 'What will the woman ask a store manager to do?', ['Send some photographs', 'Hire an assistant', 'Order more jackets', 'Postpone an opening'], '마지막 말: 자리 사진을 보내 달라고 하겠다.'))
L('lc4', '안내 방송 — 박물관', [
  ('W', 'Good morning, and welcome to the Alder Museum. Before you begin, please note one change today.', '안녕하세요, 올더 박물관에 오신 것을 환영합니다. 둘러보시기 전에 오늘 바뀐 점 한 가지를 알려 드립니다.'),
  ('W', 'The gallery on the third floor is closed while we install new lighting. It will reopen on Monday.', '3층 전시실은 새 조명을 다느라 닫혀 있습니다. 월요일에 다시 엽니다.'),
  ('W', 'To make up for this, everyone who visits today will receive a ten percent discount at the gift shop. Just show your ticket at the register.', '대신 오늘 오신 모든 분께 기념품점에서 10% 깎아 드립니다. 계산대에서 표를 보여 주세요.'),
  ('W', "Also, a guided tour of the photography collection begins at eleven. Space is limited, so if you'd like to join, please sign up at the information desk.", '또 11시에 사진 전시 해설이 시작됩니다. 자리가 많지 않으니 함께하실 분은 안내 데스크에서 신청해 주세요.')],
  Q('graphic', 'Look at the graphic. Which exhibit is unavailable today?', ['Modern Sculpture', 'Ancient Tools', 'Landscape Paintings', 'Photography'], '3층이 닫혔다 → 안내표의 3층은 Modern Sculpture.'),
  Q('detail', 'What will visitors receive today?', ['A discount at a shop', 'A free audio guide', 'A second ticket', 'A printed map'], '기념품점 10% 할인.'),
  Q('detail', 'How can listeners join a tour?', ['By signing up at a desk', 'By paying at the gift shop', 'By calling a guide', 'By going to the third floor'], '안내 데스크에서 신청한다.'),
  graphic=[['Floor', 'Exhibit'], ['1', 'Ancient Tools'], ['2', 'Landscape Paintings'], ['3', 'Modern Sculpture'], ['4', 'Photography']])
L('lc4', '직원 회의 — 여름 준비', [
  ('M', 'Thanks for coming in a few minutes early, everyone. I have good news. Last month, we served more guests than in any month since we opened.', '몇 분 일찍 와 줘서 고마워요. 좋은 소식이 있어요. 지난달에 문 연 뒤로 가장 많은 손님을 모셨어요.'),
  ('M', 'Now, the summer festival starts next week, and we expect the dining room to be full every night.', '이제 다음 주에 여름 축제가 시작돼서, 매일 밤 자리가 꽉 찰 거예요.'),
  ('M', "I know what you're thinking. We only have six servers. Well, two new people start on Monday, and both have worked in restaurants before.", '무슨 생각 하는지 알아요. 서빙 직원이 여섯뿐이죠. 월요일에 두 사람이 새로 와요. 둘 다 식당 일을 해 봤어요.'),
  ('M', 'Finally, the new summer menu is on the back table. Please take a copy and read it before your shift.', '끝으로, 새 여름 메뉴가 뒤쪽 탁자에 있어요. 한 부씩 가져가서 근무 전에 읽어 주세요.')],
  Q('detail', 'Where do the listeners most likely work?', ['At a restaurant', 'At a hotel laundry', 'At a festival office', 'At a printing company'], 'dining room, servers, menu 가 단서.'),
  Q('intent', 'Why does the speaker say, "We only have six servers"?', ['To show that he understands a concern', 'To praise a small team', 'To explain why an event was canceled', 'To ask some listeners to leave early'], '「무슨 생각 하는지 안다」 뒤에 나온 말 — 손이 모자랄까 걱정하는 것을 안다는 뜻. 이어서 해결책을 말한다.'),
  Q('detail', 'What does the speaker ask the listeners to do before their shift?', ['Read a menu', 'Clean the tables', 'Train a new employee', 'Sign a schedule'], '새 메뉴를 한 부 가져가 읽으라고 했다.'))

# 문법별 Part 5 (2026-12-27) — 토익 회화 g1~g18 의 문법 포인트마다 10문항. 새 세트는 이 아래 끝에만 더한다.
B('문법별 — 명사절 접속사 that·whether',
  ('The receptionist confirmed _____ the conference room on the fourth floor had been reserved for Tuesday afternoon.', ['that', 'what', 'which', 'about'], '빈칸 뒤가 빠진 말 없는 문장이고 「예약되었다는 것」을 확인했으니 that. what·which 는 뒤 문장에 빈자리가 있어야 한다.'),
  ('The latest survey results indicate _____ most customers prefer to receive their receipts by e-mail.', ['that', 'what', 'those', 'of which'], 'indicate 뒤에 「~라는 것」을 통째로 받는 that. 뒤 문장에 빠진 말이 없어서 what 은 안 된다.'),
  ('Mr. Pruitt asked the supplier _____ the replacement parts could be delivered before the end of the week.', ['if', 'that', 'what', 'which'], 'ask 는 「~인지」를 묻는 동사라 if(= whether). that 은 정해진 사실을 전할 때 써서 묻는 말과 맞지 않는다.'),
  ('Please let Ms. Dorsey know _____ or not you will be attending the retirement dinner on Friday.', ['whether', 'if', 'that', 'what'], '바로 뒤에 or not 을 붙일 수 있는 것은 whether 뿐이다. if or not 으로는 쓰지 않는다.'),
  ('The planning committee has not yet determined _____ to hold the annual banquet at the hotel or at the convention center.', ['whether', 'if', 'that', 'what'], '뒤에 to 부정사가 오고 「호텔이냐 컨벤션 센터냐」를 고르는 내용이라 whether to. if·that 뒤에는 to 부정사가 오지 못한다.'),
  ('The announcement _____ the factory would close for two weeks in August came as no surprise to the staff.', ['that', 'which', 'what', 'whether'], '「공장이 문을 닫는다는 발표」 — 발표의 내용을 풀어 주는 that. 뒤 문장에 빠진 말이 없어서 which 는 안 된다.'),
  ('The board spent an hour debating the question of _____ the firm should renew its lease on the downtown office.', ['whether', 'if', 'that', 'what'], '전치사 of 뒤에서 「~할지」를 나타내는 절은 whether 로 시작한다. if 와 that 은 전치사 바로 뒤에 쓰지 않는다.'),
  ('_____ the shipment arrives on time depends entirely on weather conditions at the port.', ['Whether', 'If', 'That', 'What'], '「제때 도착할지」가 문장의 주어다. 주어 자리의 「~인지」는 whether 만 되고 if 는 못 쓴다. that 은 「도착한다는 사실」이라 depends on(~에 달렸다)과 맞지 않는다.'),
  ('_____ the auditors found most troubling was the lack of receipts for travel expenses.', ['What', 'That', 'Whether', 'Which'], 'found 의 목적어가 빠져 있고 앞에 꾸밀 명사도 없으니 「~한 것」 what. that 은 빠진 말이 없는 문장 앞에 온다.'),
  ("Ms. Albrecht's main concern, as she explained during the briefing, is _____ the contractor lacks experience with projects of this size.", ['that', 'what', 'which', 'about'], '쉼표 사이 삽입구를 빼면 concern is _____ 이다. 뒤가 빠진 말 없는 문장이라 「~라는 것」 that. what 은 뒤에 빈자리가 있어야 한다.'),
)
B('문법별 — 부사절 접속사와 전치사',
  ('_____ the heavy snowfall, all deliveries scheduled for Monday morning were completed on time.', ['Despite', 'Although', 'Even though', 'However'], '뒤에 명사(the heavy snowfall)만 있으니 전치사 Despite. Although·Even though 는 뒤에 주어와 동사가 와야 한다.'),
  ('Employees may not use the loading dock entrance _____ the new security gates are being installed.', ['while', 'during', 'despite', 'meanwhile'], '뒤에 주어(gates)와 동사(are being installed)가 있으니 접속사 while. during 은 뜻은 같아도 명사만 받는다.'),
  ('_____ the renovation of the east wing, the accounting department will work from the third-floor conference rooms.', ['During', 'While', 'When', 'As soon as'], '쉼표 앞에 동사가 없고 명사(the renovation)뿐이라 전치사 During. 나머지는 접속사라 주어와 동사가 필요하다.'),
  ('The outdoor product launch was moved to the main lobby _____ a forecast of thunderstorms.', ['because of', 'because', 'as though', 'so that'], '뒤가 명사(a forecast)로 끝나니 전치사 because of. because 뒤에는 주어와 동사가 온다.'),
  ('_____ Mr. Calloway has been with the firm for only six months, he has already secured three major accounts.', ['Although', 'Despite', 'In spite of', 'Nevertheless'], '뒤에 주어와 동사(has been)가 있으니 접속사 Although. Despite·In spite of 는 전치사, Nevertheless 는 부사라 두 문장을 잇지 못한다.'),
  ('Refunds cannot be processed _____ the original receipt is presented at the customer service counter.', ['unless', 'without', 'despite', 'regardless of'], '「영수증을 내지 않으면」 — 뒤에 주어와 동사(is presented)가 있어 접속사 unless. without 은 전치사라 명사만 온다.'),
  ('Please keep a copy of the signed contract _____ the original is misplaced during the office relocation.', ['in case', 'in case of', 'due to', 'whereas'], '「원본을 잃어버릴 때를 대비해」 — 뒤에 주어와 동사가 있으니 in case. in case of 는 명사만 받는다(in case of fire).'),
  ('_____ all the invoices have been verified, the finance team will release payment to the vendors.', ['Once', 'Upon', 'Following', 'Prior to'], '「확인이 끝나면」 — 주어와 동사(have been verified)를 이끄는 접속사는 Once 뿐이다. 나머지는 전치사다.'),
  ('_____ that the supplier has missed two consecutive deadlines, the purchasing manager is considering other vendors.', ['Given', 'Because of', 'Owing to', 'Thanks to'], 'Given that + 주어 + 동사 = 「~라는 점을 생각하면」. 나머지는 전치사라 that 절 앞에 오지 못하고 명사만 받는다.'),
  ('The keynote address, _____ scheduled to last forty minutes, ran for more than an hour because of audience questions.', ['though', 'despite', 'in spite of', 'however'], 'though (it was) scheduled — 접속사 뒤에서 「주어 + be」가 줄어든 꼴이다. despite·in spite of 뒤에는 과거분사만 올 수 없다.'),
)
B('문법별 — 상관접속사',
  ('Visitors may pay the parking fee with _____ cash or a credit card at the exit booth.', ['either', 'both', 'neither', 'not only'], '뒤에 or 가 있으니 either A or B(둘 중 하나). both 는 and, neither 는 nor 와 짝이다.'),
  ('The new intern is _____ punctual and eager to learn, which has impressed the entire sales department.', ['both', 'either', 'neither', 'whether'], '뒤에 and 가 있으니 both A and B(둘 다).'),
  ("Neither the printed brochure _____ the company Web site lists the store's holiday hours.", ['nor', 'or', 'and', 'but'], '앞에 Neither 가 있으니 짝은 nor(둘 다 아니다).'),
  ('The consulting firm offers _____ financial planning but also legal advice to small business owners.', ['not only', 'either', 'both', 'neither'], '뒤의 but also 와 짝이 되는 것은 not only.'),
  ('Both the lease agreement _____ the insurance certificate must be submitted before tenants receive their keys.', ['and', 'or', 'nor', 'as well'], '앞에 Both 가 있으니 짝은 and. as well 은 as 가 하나 더 있어야(as well as) 잇는 말이 된다.'),
  ('The delay was caused not by a shortage of materials _____ by a scheduling error at the plant.', ['but', 'and', 'so', 'then'], 'not A but B = A 가 아니라 B. 앞의 not by 와 뒤의 by 가 짝을 이룬다.'),
  ('Travel expenses, _____ meal costs, will be reimbursed within two weeks of the trip.', ['as well as', 'both', 'either', 'not only'], 'A as well as B = B 뿐 아니라 A 도. both·either·not only 는 뒤에 짝(and·or·but also)이 있어야 한다.'),
  ('Either the department heads or the vice president _____ expected to attend the budget hearing on Thursday.', ['is', 'are', 'have', 'being'], 'either A or B 가 주어이면 동사는 가까운 B 에 맞춘다. the vice president 가 단수라 is.'),
  ('_____ the regional manager, who visited the site twice last week, nor the inspectors noticed the crack in the foundation.', ['Neither', 'Either', 'Both', 'Not only'], '삽입구 뒤에 멀리 떨어진 nor 가 단서다. nor 의 짝은 Neither.'),
  ('Not only _____ the shipment arrive three days late, but several of the cartons were also damaged.', ['did', 'has', 'was', 'had'], 'Not only 가 문장 맨 앞에 오면 「조동사 + 주어 + 동사원형」으로 뒤집힌다. 뒤가 원형 arrive 이니 did. has·had 뒤에는 arrived 가 와야 한다.'),
)
B('문법별 — 관계대명사',
  ('The folders _____ were left in the meeting room belong to the legal department.', ['that', 'who', 'whose', 'what'], '앞 명사가 사물(folders)이고 뒤에 주어가 빠져 있으니 that. who 는 사람, what 은 앞에 명사가 없을 때 쓴다.'),
  ('Ms. Okafor, _____ joined the firm as an intern, now oversees the entire research division.', ['who', 'that', 'whom', 'which'], '사람이고 joined 의 주어 자리라 who. 쉼표 뒤에는 that 을 쓰지 않는다.'),
  ('The marketing director praised the designer _____ logo was chosen for the new product line.', ['whose', 'who', 'which', 'whom'], '「그 디자이너의 로고」 — 뒤 명사 logo 의 주인을 나타내니 소유격 whose.'),
  ('Please review _____ the client requested in her e-mail before you prepare the estimate.', ['what', 'that', 'whose', 'whom'], '앞에 꾸밀 명사가 없고 requested 의 목적어가 빠져 있으니 「~한 것」 what.'),
  ('The candidate _____ the hiring committee interviewed yesterday has ten years of experience in logistics.', ['whom', 'whose', 'which', 'what'], '사람이고 interviewed 의 목적어 자리라 whom. whose 뒤에는 주인이 있는 명사가 바로 와야 한다.'),
  ('The warehouse in _____ the seasonal inventory is stored will be inspected next Wednesday.', ['which', 'that', 'where', 'what'], '전치사 in 바로 뒤에는 which 만 온다. that 과 where 는 전치사 뒤에 쓰지 못한다.'),
  ('The firm hired twelve new accountants, most of _____ had previously worked for government agencies.', ['whom', 'who', 'them', 'which'], '「그들 대부분」 — of 뒤라 목적격이고 사람이라 whom. them 은 두 문장을 이어 주지 못한다.'),
  ('Mr. Vasquez missed his connecting flight, _____ meant that the product demonstration had to be postponed.', ['which', 'that', 'what', 'it'], '앞 문장 전체(비행기를 놓친 일)를 받는 쉼표 뒤 which. it 은 접속사가 없어 두 문장을 잇지 못한다.'),
  ('The city _____ the board selected for the new headquarters has an excellent public transit system.', ['that', 'where', 'what', 'whose'], '장소 명사라고 늘 where 는 아니다. selected 의 목적어가 빠져 있으니 that. where 뒤에는 빠진 말이 없는 문장이 온다.'),
  ('The consultant _____ the directors believe is best qualified to lead the restructuring will be introduced on Monday.', ['who', 'whom', 'whose', 'which'], 'the directors believe 는 끼워 넣은 말이다. 빼고 보면 is best qualified 의 주어 자리라 who. believe 의 목적어처럼 보여 whom 을 고르기 쉽다.'),
)
B('문법별 — 시간 전치사',
  ('The quarterly sales meeting will begin promptly _____ 9:30 A.M. in the main auditorium.', ['at', 'on', 'in', 'for'], '시각 앞에는 at. on 은 날짜·요일, in 은 달·해 앞에 쓴다.'),
  ('Ms. Tanaka has worked in the purchasing department _____ nearly eleven years.', ['for', 'since', 'during', 'by'], '「11년 동안」 — 기간의 길이 앞에는 for. since 뒤에는 시작한 시점이 온다.'),
  ('All expense reports must be submitted _____ the last business day of the month.', ['by', 'until', 'within', 'among'], '제출은 한 번에 끝나는 일이라 「늦어도 그날까지」 by. until 은 그때까지 계속되는 일에 쓴다.'),
  ('The pharmacy on Grant Avenue stays open _____ midnight on weekdays and 10 P.M. on weekends.', ['until', 'by', 'within', 'during'], 'stay open(계속 열려 있다)처럼 이어지는 상태에는 until. by 는 그때까지 끝내는 일에 쓴다.'),
  ('The technician said that the server would be back online _____ about twenty minutes.', ['in', 'by', 'until', 'since'], '「20분쯤 뒤에」 — 지금부터 걸리는 시간은 in. by·until·since 뒤에는 시간의 길이가 아니라 시점이 온다.'),
  ('Members who renew _____ thirty days of the expiration date will keep their current monthly rate.', ['within', 'by', 'until', 'since'], '「만료일로부터 30일 안에」 — 기간 + of 앞에는 within. by 와 until 뒤에는 시점이 온다.'),
  ('The Riverside branch has doubled its customer base _____ its relocation to the shopping district.', ['since', 'from', 'until', 'at'], '현재완료(has doubled)와 함께 「이전한 뒤로 지금까지」를 나타내는 since.'),
  ('Sales of the new tablet remained strong _____ the holiday season, exceeding projections every single week.', ['throughout', 'between', 'among', 'along'], '「연휴 기간 내내」 — 처음부터 끝까지는 throughout. 뒤의 every single week 가 단서다.'),
  ('_____ January 1, all contractors will be required to wear photo identification badges while on company property.', ['As of', 'Within', 'During', 'Since'], 'as of + 날짜 = 「~부터」(새 규칙이 시작되는 날). Since 는 과거부터 지금까지라 will 과 맞지 않는다.'),
  ('Passengers should arrive at the gate at least forty minutes _____ the scheduled departure time.', ['prior to', 'ahead', 'in advance', 'previously'], 'prior to + 명사 = ~보다 앞서. ahead 와 in advance 는 of 가 있어야 명사를 받고, previously 는 부사다.'),
)
B('문법별 — 접속부사',
  ('Mr. Lindqvist will be out of the office all next week. _____, the budget review has been moved to the following Monday.', ['Therefore', 'However', 'Otherwise', 'For example'], '자리를 비운다 → 그래서 검토를 미뤘다. 원인과 결과를 잇는 Therefore.'),
  ('Fuel prices rose sharply last quarter. _____, the delivery company increased its shipping rates by five percent.', ['As a result', 'However', 'Otherwise', 'For instance'], '연료비가 올랐다 → 그 결과 운임을 올렸다. As a result = 그 결과.'),
  ('Please submit your timesheet by noon on Friday; _____, your paycheck may be delayed until the following week.', ['otherwise', 'therefore', 'moreover', 'likewise'], '「내지 않으면」 급여가 늦어진다 — 앞 내용을 따르지 않을 때의 결과는 otherwise.'),
  ('The apartment is a short walk from the subway station. _____, the rent includes all utilities and Internet service.', ['In addition', 'However', 'Otherwise', 'As a result'], '좋은 점에 좋은 점을 하나 더 보태니 In addition(게다가). 역이 가까워서 공과금이 포함되는 것은 아니니 As a result 는 아니다.'),
  ('The hotel offers several services for business travelers. _____, guests may print documents free of charge at the front desk.', ['For example', 'However', 'Otherwise', 'Nevertheless'], '여러 서비스가 있다고 한 뒤 그중 하나(무료 인쇄)를 드니 For example.'),
  ('The board decided not to renovate the old headquarters. _____, it will lease two floors in a new building nearby.', ['Instead', 'Otherwise', 'Likewise', 'For example'], '고치지 않기로 했다 → 「그 대신」 새 건물을 빌린다. 하지 않는 일 뒤에 대신 하는 일이 오면 Instead.'),
  ('The technicians will spend the morning replacing the server. _____, employees are asked to save their files on portable drives.', ['Meanwhile', 'Nevertheless', 'Otherwise', 'For example'], '서버를 바꾸는 「그동안」 직원들이 할 일을 알린다. 같은 시간에 벌어지는 일은 Meanwhile.'),
  ('The product received positive reviews; _____, first-quarter sales were lower than expected.', ['nevertheless', 'although', 'despite', 'whereas'], '세미콜론 뒤, 쉼표 앞은 접속부사 자리다. although·whereas 는 접속사, despite 는 전치사라 이 자리에 못 온다.'),
  ('Most of the applicants had strong technical skills; few, _____, had any experience managing a team.', ['however', 'therefore', 'moreover', 'otherwise'], '기술은 뛰어났다 ↔ 팀을 이끈 경험은 거의 없었다. 접속부사는 이렇게 문장 가운데 쉼표 사이에도 들어간다.'),
  ('The new assembly line did not slow production, as some managers had feared; _____, output rose by nearly ten percent.', ['in fact', 'otherwise', 'for example', 'likewise'], '「느려지지 않았다」에 이어 「오히려 늘었다」고 더 세게 말하니 in fact(실제로는).'),
)
B('문법별 — 부정대명사',
  ('My laptop charger stopped working this morning, so I borrowed _____ from the IT help desk.', ['one', 'it', 'other', 'them'], '고장 난 바로 그 충전기가 아니라 같은 종류의 아무 하나를 빌렸으니 one. it 은 고장 난 그것을 가리킨다.'),
  ('The conference call ran long, so the team scheduled _____ meeting for Thursday to finish the agenda.', ['another', 'other', 'others', 'the others'], '「회의를 한 번 더」 — 단수 명사 meeting 앞에서 「또 하나의」는 another. other 뒤에는 복수 명사가 온다.'),
  ('Ms. Reyes held the door open with one hand and carried the sample case in _____.', ['the other', 'another', 'other', 'others'], '손은 둘뿐이라 한 손(one hand) 다음 남은 하나는 the other.'),
  ('Some employees prefer to work from home, while _____ find the office more productive.', ['others', 'another', 'the other', 'other'], 'some ~, others ~ = 어떤 사람들은 ~, 또 다른 사람들은 ~. 동사 find 가 복수형이라 단수인 another·the other 는 안 된다.'),
  ('Please contact Ms. Hahn if you have any _____ questions about the relocation package.', ['other', 'another', 'others', 'the others'], '복수 명사 questions 를 꾸미는 자리라 other. others 는 혼자 쓰는 대명사라 뒤에 명사가 오지 않는다.'),
  ('Of the five proposals submitted, only one met the budget limit; _____ were all rejected by the committee.', ['the others', 'another', 'the other', 'other'], '다섯 중 하나를 뺀 「나머지 전부」는 the others. 동사 were 가 복수라 the other(남은 하나)는 맞지 않는다.'),
  ('_____ of the delegates was given a name badge and a printed copy of the program.', ['Each', 'All', 'Every', 'Both'], '동사가 단수 was 이니 Each(저마다). All·Both 는 복수 동사를 받고, Every 는 of 앞에 혼자 쓰지 못한다.'),
  ('The two branch managers have agreed to share monthly sales data with _____.', ['each other', 'another', 'other', 'themselves'], '두 사람이 「서로」 주고받으니 each other. themselves 는 「자기 자신들과」라는 뜻이 되어 맞지 않는다.'),
  ('The renovation is behind schedule and will require _____ three weeks to complete.', ['another', 'other', 'others', 'the others'], 'another + 숫자 + 복수 명사 = 「~ 더」. three weeks 를 한 덩어리로 보아 another 를 쓴다.'),
  ("Two vendors submitted bids for the catering contract, but _____ was able to meet the committee's price requirements.", ['neither', 'both', 'either', 'any'], '둘 가운데 「어느 쪽도 ~않다」는 neither. but 뒤에 안 좋은 결과가 오고 동사가 단수 was 라 both 는 안 된다.'),
)
B('문법별 — 가산·불가산 명사',
  ('The office manager ordered new _____ for the reception area, including two sofas and a coffee table.', ['furniture', 'furnitures', 'a furniture', 'furnished'], 'furniture 는 셀 수 없는 명사라 s 도 a 도 붙지 않는다.'),
  ('Passengers on international flights may check two pieces of _____ free of charge.', ['luggage', 'luggages', 'a luggage', 'lugging'], 'luggage 는 셀 수 없어서 a piece of 로 센다. 복수형을 만들지 않는다.'),
  ('For more _____ about our membership plans, please visit the front desk or call our office.', ['information', 'informations', 'an information', 'informative'], 'information 은 셀 수 없는 명사라 s 나 an 을 붙이지 않는다.'),
  ('The help desk did not receive _____ complaints about the new e-mail system last week.', ['many', 'much', 'a little', 'little'], 'complaints 는 셀 수 있는 복수 명사라 many. much·little 은 셀 수 없는 명사 앞에 쓴다.'),
  ('Because the seminar was announced so late, very _____ people were able to register in time.', ['few', 'little', 'much', 'less'], 'people 은 셀 수 있는 복수 명사라 few(거의 없는). little 은 셀 수 없는 명사 앞에 온다.'),
  ('With so _____ time remaining before the deadline, the editors decided to postpone the final chapter review.', ['little', 'few', 'many', 'less'], 'time(시간)은 셀 수 없으니 little. few·many 는 복수 명사 앞에 쓰고, so 뒤에 비교급 less 는 오지 않는다.'),
  ('Contractors must obtain a parking _____ from the security office before entering the garage.', ['permit', 'permission', 'permitting', 'permitted'], '앞에 a 가 있으니 셀 수 있는 명사 permit(허가증). permission(허가)은 셀 수 없어 a 를 붙이지 않는다.'),
  ('A large _____ of merchandise was damaged when the storage room flooded over the weekend.', ['amount', 'number', 'many', 'few'], 'merchandise 는 셀 수 없는 명사라 a large amount of. a number of 뒤에는 복수 명사가 온다.'),
  ('The new packaging process produces _____ waste and requires fewer workers than the previous method.', ['less', 'fewer', 'few', 'many'], 'waste(폐기물)는 셀 수 없어서 less, workers 는 셀 수 있어서 fewer. 뒤의 than 때문에 비교급이 필요하다.'),
  ('Ms. Ostrowski has requested _____ from all three suppliers before she chooses one for the office renovation.', ['estimates', 'estimate', 'estimating', 'estimated'], 'estimate(견적서)는 셀 수 있는 명사라 a 없이 단수로 쓸 수 없다. 세 업체에서 받으니 복수 estimates.'),
)
B('문법별 — 부사',
  ('By the time the keynote speaker arrived, most of the audience had _____ taken their seats.', ['already', 'yet', 'still', 'ever'], '「이미 자리에 앉아 있었다」 — had 와 과거분사 사이, 긍정문의 「이미」는 already.'),
  ('The contractor has not _____ submitted a final estimate for the roof repairs.', ['yet', 'already', 'still', 'almost'], 'has not yet p.p. = 아직 ~하지 않았다. still 은 not 앞(still has not)에 온다.'),
  ("Although the sale ended last week, some discounted items are _____ available on the store's Web site.", ['still', 'yet', 'ever', 'hardly'], '할인은 끝났지만 「여전히」 살 수 있다 — still. yet 은 부정문·의문문에서 쓴다.'),
  ('_____ all of the tickets for the charity concert were sold within the first hour.', ['Almost', 'Most', 'Hardly', 'Near'], 'almost all of = 거의 모든. Most 는 all 없이 most of the tickets 로 쓴다.'),
  ('The new air conditioner is so quiet that employees can _____ hear it running.', ['hardly', 'hard', 'nearly', 'closely'], '너무 조용해서 「거의 들리지 않는다」 — 부정의 뜻을 가진 hardly. hard 는 「열심히·세게」다.'),
  ('The design team worked _____ to finish the catalog before the printing deadline.', ['hard', 'hardly', 'hardness', 'hardy'], '「열심히 일했다」는 worked hard. hardly 는 「거의 ~않다」라는 전혀 다른 뜻이다.'),
  ('Several customers have complained _____ about long wait times at the downtown service center.', ['lately', 'late', 'lateness', 'latest'], '현재완료(have complained)와 어울리는 「요즘」은 lately. late 는 「늦게」다.'),
  ('Ms. Farrow comes _____ recommended by her former supervisors at the architecture firm.', ['highly', 'high', 'higher', 'height'], 'highly recommended = 적극 추천받은. 「매우」라는 뜻으로 분사를 꾸밀 때는 highly, high 는 높이를 말한다.'),
  ('The city council has _____ to announce a completion date for the bridge repairs.', ['yet', 'ever', 'already', 'never'], 'have yet to + 동사원형 = 아직 ~하지 않았다. not 없이 부정의 뜻이 되는 굳은 표현이다.'),
  ('The catering order arrived so late that the staff had _____ enough time to set the tables before guests appeared.', ['barely', 'rarely', 'closely', 'lately'], '너무 늦게 와서 시간이 「겨우·간신히」 있었다 — barely. rarely 는 「드물게」(횟수)라 맞지 않는다.'),
)
B('문법별 — 혼동 형용사',
  ('Ms. Bower is _____ that the new store will attract customers from neighboring towns.', ['confident', 'confidential', 'confidence', 'confidently'], 'be confident that = ~라고 확신하다. confidential 은 「기밀의」다.'),
  ('The marketing campaign led to a _____ increase in online orders during the spring season.', ['considerable', 'considerate', 'consideration', 'considering'], '「상당한 증가」 — considerable. considerate 는 「남을 배려하는」이라 사람에게 쓴다.'),
  ('The product launch was so _____ that the first shipment sold out in two days.', ['successful', 'successive', 'success', 'succeed'], '이틀 만에 다 팔렸으니 「성공적인」 successful. successive 는 「잇따른」이다.'),
  ("The central bank's report predicts slower _____ growth in the coming year.", ['economic', 'economical', 'economy', 'economically'], '「경제 성장」은 economic growth. economical 은 「돈이 덜 드는, 알뜰한」이다.'),
  ('Documents containing _____ customer data should be shredded rather than placed in recycling bins.', ['sensitive', 'sensible', 'sensibly', 'sense'], '파쇄해야 하는 「민감한」 정보 — sensitive. sensible 은 「분별 있는, 현명한」이다.'),
  ('The insurance plan offers _____ coverage, including dental and vision care, to all full-time employees.', ['comprehensive', 'comprehensible', 'comprehension', 'comprehend'], '치과·안과까지 다 들어 있는 「종합」 보장 — comprehensive. comprehensible 은 「이해할 수 있는」이다.'),
  ('After the joint training session, the participants returned to their _____ departments.', ['respective', 'respectful', 'respectable', 'respecting'], '「각자의 부서」 — respective. respectful 은 「공손한」, respectable 은 「존경할 만한」이다.'),
  ('The customer service team has been highly _____ to complaints since the new ticketing system was introduced.', ['responsive', 'responsible', 'response', 'responding'], 'be responsive to = ~에 빠르게 대응하다. responsible 은 뒤에 for 가 와서 「~을 책임지는」이다.'),
  ('Because the region is heavily _____ on tourism, local shops close early during the winter months.', ['reliant', 'reliable', 'reliably', 'reliance'], 'be reliant on = ~에 기대다. reliable 은 「믿을 만한」이고 뒤에 on 이 오지 않는다.'),
  ("Despite initial doubts among investors, the firm's proposal to merge with its rival received a _____ response from shareholders.", ['favorable', 'favorite', 'favor', 'favorably'], '처음엔 의심했지만(Despite) 「호의적인」 반응을 얻었다 — favorable. favorite 는 「가장 좋아하는」이다.'),
)
B('문법별 — to부정사',
  ('The catering company has agreed _____ vegetarian meals for all three days of the conference.', ['to provide', 'providing', 'provide', 'provided'], 'agree 뒤에는 to 부정사가 온다(~하기로 동의하다).'),
  ('Mr. Dunn called the airline _____ his reservation for the Thursday flight to Portland.', ['to confirm', 'confirm', 'confirmed', 'confirmation'], '「예약을 확인하려고」 전화했다 — 목적을 나타내는 to 부정사. 문장의 동사는 이미 called 가 있다.'),
  ('All staff members will have an opportunity _____ questions at the end of the town hall meeting.', ['to ask', 'asking', 'asked', 'asks'], 'opportunity to + 동사원형 = ~할 기회. 명사를 뒤에서 꾸미는 to 부정사다.'),
  ('The supervisor reminded the night crew _____ the loading doors before leaving the building.', ['to lock', 'locking', 'lock', 'locked'], 'remind + 사람 + to 부정사 = ~에게 ~하라고 일러 주다.'),
  ('The landlord is willing _____ the rent if the tenant signs a three-year lease.', ['to lower', 'lowering', 'lower', 'lowered'], 'be willing to + 동사원형 = 기꺼이 ~하다.'),
  ('_____ reduce paper waste, the accounting office now sends all invoices electronically.', ['In order to', 'So that', 'For', 'Due to'], '뒤에 동사원형 reduce 가 오니 In order to(~하기 위해). So that 뒤에는 주어와 동사, For·Due to 뒤에는 명사가 온다.'),
  ('Visitors are not permitted _____ photographs inside the research laboratory without written approval.', ['to take', 'taking', 'take', 'taken'], 'permit + 사람 + to 부정사가 수동태가 된 꼴이다. be permitted to + 동사원형 = ~해도 된다.'),
  ('The updated payroll system lets managers _____ employee timesheets from their phones.', ['view', 'to view', 'viewing', 'viewed'], 'let + 목적어 뒤에는 to 없이 동사원형이 온다. allow 였다면 to view 가 맞다.'),
  ('The outdated accounting software needs _____ before the fiscal year ends in June.', ['to be replaced', 'to replace', 'replace', 'being replaced'], '소프트웨어는 교체되는 쪽이고 뒤에 목적어가 없으니 수동형 to be replaced. to replace 라면 무엇을 바꾸는지가 뒤에 와야 한다.'),
  ('According to the tracking record, the shipment appears _____ to the wrong warehouse sometime last weekend.', ['to have been delivered', 'to deliver', 'to be delivering', 'having delivered'], '지금 보기에(appears) 지난 주말에 이미 일어난 일이라 완료형 to have p.p. 이고, 짐은 배달되는 쪽이라 수동이다.'),
)
B('문법별 — 동명사',
  ('The team finished _____ the product samples just before the courier arrived.', ['packing', 'to pack', 'pack', 'packed'], 'finish 뒤에는 동명사(-ing)가 온다.'),
  ('Ms. Lowell is considering _____ a part-time assistant to handle customer inquiries.', ['hiring', 'to hire', 'hire', 'hired'], 'consider 뒤에는 동명사가 온다(~할까 생각하다).'),
  ('Please read the safety instructions carefully before _____ the machine for the first time.', ['operating', 'operate', 'operated', 'operation'], '전치사 before 뒤이고 목적어(the machine)가 따라오니 동명사. 명사 operation 은 목적어를 바로 받지 못한다.'),
  ('You can save time by _____ your boarding pass at home before you leave for the airport.', ['printing', 'print', 'printed', 'to print'], 'by + -ing = ~함으로써. 전치사 뒤에는 동명사가 온다.'),
  ("_____ a detailed record of all client meetings is one of the assistant's main duties.", ['Keeping', 'Keep', 'Kept', 'Keeps'], '동사 is 앞 주어 자리다. 「기록을 남기는 것」 — 동명사가 주어가 된다.'),
  ("The consultant recommended _____ the store's opening hours during the summer tourist season.", ['extending', 'to extend', 'extend', 'extended'], 'recommend 뒤에는 동명사가 온다. to 부정사는 바로 오지 않는다.'),
  ('The new receptionist had difficulty _____ the telephone system during her first week.', ['learning', 'to learn', 'learn', 'learned'], 'have difficulty + -ing = ~하는 데 애를 먹다.'),
  ('The bakery is committed to _____ only locally grown ingredients in all of its breads and pastries.', ['using', 'use', 'used', 'usage'], 'be committed to 의 to 는 전치사라 뒤에 동명사가 온다. to 부정사로 보고 use 를 고르기 쉽다.'),
  ('Despite _____ several requests for an extension, the contractor insisted on the original completion date.', ['receiving', 'received', 'receipt', 'to receive'], '전치사 Despite 뒤이고 목적어(several requests)가 있으니 동명사. 명사 receipt 는 뒤에 of 가 있어야 한다.'),
  ('The trade fair in Lyon, though expensive to attend, is well worth _____ for any firm seeking overseas buyers.', ['visiting', 'to visit', 'visit', 'visited'], 'be worth + -ing = ~할 만하다. worth 뒤에는 to 부정사가 오지 않는다.'),
)
B('문법별 — 분사형 형용사',
  ("Many shoppers were _____ with the quality of the store's new line of kitchenware.", ['satisfied', 'satisfying', 'satisfy', 'satisfaction'], '손님은 만족을 느끼는 쪽이라 -ed. be satisfied with = ~에 만족하다.'),
  ('The instructions for assembling the bookshelf were so _____ that several customers called for help.', ['confusing', 'confused', 'confuse', 'confusion'], '설명서는 사람을 헷갈리게 하는 쪽이라 -ing. 헷갈린 사람은 confused.'),
  ('Ms. Grant was _____ to learn that her proposal had been selected by the review panel.', ['delighted', 'delighting', 'delight', 'delightful'], '기쁨을 느끼는 사람이 주어라 -ed. delightful 은 기쁨을 주는 것에 쓴다.'),
  ('The sales team received some _____ news about the contract renewal this morning.', ['encouraging', 'encouraged', 'encourage', 'encouragement'], '소식은 힘을 주는 쪽이라 -ing. encouraged 는 힘을 얻은 사람에게 쓴다.'),
  ('Anyone _____ in volunteering at the charity run should sign up at the reception desk.', ['interested', 'interesting', 'interest', 'interests'], '「관심이 있는 사람」 — 관심을 느끼는 쪽이라 -ed. interested in 으로 쓴다.'),
  ('After a _____ twelve-hour flight, the delegates went straight to their hotel to rest.', ['tiring', 'tired', 'tire', 'tiredly'], '비행은 사람을 지치게 하는 쪽이라 -ing. 지친 사람은 tired.'),
  ('The director was _____ by how quickly the interns learned the inventory software.', ['impressed', 'impressing', 'impressive', 'impress'], '이사는 감명을 받은 쪽이라 -ed. impressive 는 감명을 주는 것에 쓰고 뒤에 by 가 오지 않는다.'),
  ('First-quarter earnings were _____, falling well below the figures analysts had forecast.', ['disappointing', 'disappointed', 'disappoint', 'disappointment'], '실적은 실망을 주는 쪽이라 -ing. disappointed 는 실망한 사람에게 쓴다.'),
  ('Mr. Hale is known as a _____ supervisor who expects every report to be perfect.', ['demanding', 'demanded', 'demand', 'demands'], 'demanding = 요구가 많은, 까다로운. 사람이어도 남에게 요구하는 쪽이라 -ing 다.'),
  ('The repeated delays in shipping left many long-time customers _____ and unwilling to place further orders.', ['frustrated', 'frustrating', 'frustrate', 'frustration'], 'leave + 목적어 + 형용사. 손님은 답답함을 느끼는 쪽이라 -ed. 주어 delays 를 보고 -ing 를 고르기 쉽다.'),
)
B('문법별 — 분사',
  ("The courier will pick up the _____ packages from the mailroom at four o'clock.", ['sealed', 'sealing', 'seal', 'seals'], '「봉해진 소포」 — 소포는 봉해지는 쪽이라 과거분사.'),
  ('The _____ number of online orders has forced the company to hire additional packers.', ['growing', 'grown', 'grow', 'grows'], '「늘어나는 주문 수」 — 수가 스스로 늘고 있으니 현재분사.'),
  ("The documents _____ in the top drawer are needed for this afternoon's audit.", ['stored', 'storing', 'store', 'stores'], '「서랍에 보관된 서류」 — 서류는 보관되는 쪽이라 과거분사. 문장의 동사는 are needed 하나다.'),
  ('Passengers _____ to Hartford should proceed to Platform 6 for the connecting train.', ['traveling', 'traveled', 'travel', 'travels'], '「하트퍼드로 가는 승객」 — 승객이 직접 가는 쪽이라 현재분사. 동사는 should proceed 가 따로 있다.'),
  ('When _____ a claim for travel expenses, be sure to attach all original receipts.', ['submitting', 'submitted', 'submit', 'submission'], 'When (you are) submitting — 접속사 뒤에 분사가 남은 꼴이다. 뒤에 목적어(a claim)가 있으니 현재분사.'),
  ('_____ in 1982, the family-owned bakery now operates eleven shops across the state.', ['Founded', 'Founding', 'Found', 'To found'], '주어인 빵집은 세워진 쪽이라 과거분사 Founded 로 시작한다.'),
  ('_____ to reduce costs, the airline has stopped serving free meals on short flights.', ['Hoping', 'Hoped', 'Hope', 'Hopes'], '주어인 항공사가 스스로 바라는 쪽이라 현재분사 Hoping(~을 바라며).'),
  ('The agency sent a letter _____ residents of the planned road closures near the stadium.', ['informing', 'informed', 'inform', 'information'], '「주민들에게 알리는 편지」 — 뒤에 목적어 residents 가 있으니 현재분사. 과거분사 뒤에는 목적어가 오지 않는다.'),
  ('With the final inspection _____ for Friday, the contractors are working overtime to finish the lobby.', ['scheduled', 'scheduling', 'schedule', 'schedules'], 'with + 명사 + 분사 = ~가 ~한 채로. 점검은 일정이 잡히는 쪽이라 과거분사.'),
  ('Any funds _____ in the training budget at the end of the year will be returned to the head office.', ['remaining', 'remained', 'remain', 'remains'], 'remain 은 목적어가 없는 동사라 「~된」 뜻의 과거분사로 꾸미지 못한다. 「남아 있는 돈」은 늘 remaining. 문장의 동사는 will be returned 다.'),
)
B('문법별 — 동사의 종류',
  ('Please _____ the front desk if you need extra towels or pillows during your stay.', ['contact', 'respond', 'reply', 'talk'], 'contact 는 전치사 없이 바로 목적어를 받는다. 나머지는 to 가 필요하다.'),
  ('The delivery truck _____ at the warehouse two hours later than expected.', ['arrived', 'reached', 'approached', 'entered'], '뒤에 at 이 있으니 arrive at. 나머지 셋은 전치사 없이 바로 목적어를 받는다.'),
  ("All food vendors at the street fair must _____ with the city's safety regulations.", ['comply', 'obey', 'follow', 'observe'], 'comply with = ~을 지키다. obey·follow·observe 는 with 없이 목적어를 받는다.'),
  ('Sales figures _____ steady throughout the summer despite the increase in prices.', ['remained', 'maintained', 'retained', 'preserved'], 'remain + 형용사 = 계속 ~한 상태이다. 나머지는 뒤에 목적어(명사)가 와야 한다.'),
  ('The manager _____ the staff that the office would close early on Friday.', ['told', 'said', 'explained', 'mentioned'], 'tell 만 「사람 + that 절」을 바로 받는다. say·explain·mention 은 사람 앞에 to 가 필요하다.'),
  ('The airline _____ passengers of the sudden gate change by text message.', ['notified', 'announced', 'reported', 'explained'], 'notify + 사람 + of + 내용 = ~에게 ~을 알리다. 나머지는 사람을 바로 목적어로 받지 못한다.'),
  ('The landlord plans to _____ the rent on all commercial units by four percent in January.', ['raise', 'rise', 'arise', 'rising'], '뒤에 목적어 the rent 가 있으니 raise(~을 올리다). rise 는 스스로 오르는 것이라 목적어가 없다.'),
  ('The orientation program _____ new hires with the information they need for their first week.', ['provides', 'offers', 'gives', 'sends'], 'provide + 사람 + with + 물건. offer·give·send 는 with 없이 「사람 + 물건」을 나란히 쓴다.'),
  ('After nearly six hours of discussion, the two negotiating teams finally _____ an agreement on delivery terms.', ['reached', 'arrived', 'agreed', 'came'], 'reach an agreement = 합의에 이르다. reach 는 전치사가 없다. arrive 는 at, come 은 to 가 있어야 한다.'),
  ("Online purchases now _____ for more than half of the retailer's total annual revenue.", ['account', 'consist', 'occupy', 'explain'], 'account for = (비율을) 차지하다. consist 는 of 와 쓰고, occupy·explain 은 전치사 없이 목적어를 받는다.'),
)
B('문법별 — 수동태',
  ('The annual company picnic _____ at Riverside Park every summer, rain or shine.', ['is held', 'holds', 'is holding', 'has held'], '야유회는 열리는 쪽이고 뒤에 목적어가 없으니 수동태 is held.'),
  ('Reservations for the private dining room can _____ online or by calling the restaurant directly.', ['be made', 'make', 'be making', 'have made'], '예약은 사람이 하는 것이라 수동태. 조동사 can 뒤에는 be + 과거분사.'),
  ('The broken window in the staff lounge has already _____ by the maintenance crew, so the room is open again.', ['been replaced', 'replaced', 'replacing', 'be replaced'], '창문은 교체되는 쪽이고 by 가 있다. has 뒤의 수동태는 been + 과거분사.'),
  ('The conference room is currently _____, so the meeting will take place in the cafeteria.', ['being painted', 'painting', 'been painted', 'to paint'], '「지금 칠해지는 중」 — 진행 수동태 is being p.p. 방이 칠하는 것이 아니니 painting 은 안 된다.'),
  ("The board of directors _____ the merger proposal unanimously at yesterday's meeting.", ['approved', 'was approved', 'approving', 'has been approved'], '뒤에 목적어(the merger proposal)가 있으니 능동태다. 수동태 뒤에는 목적어가 오지 않는다.'),
  ('Each meeting room is equipped _____ a projector and a video conferencing system.', ['with', 'by', 'for', 'to'], 'be equipped with = ~을 갖추고 있다. 수동태라고 늘 by 가 오는 것은 아니다.'),
  ('Each member of the design team _____ a bonus by the company president for finishing ahead of schedule.', ['was awarded', 'awarded', 'has awarded', 'was awarding'], 'by the company president 가 있으니 팀원은 받는 쪽이다. award + 사람 + 물건의 수동태는 뒤에 물건(a bonus)이 남는다.'),
  ('The power outage _____ shortly after the evening shift began, halting production for two hours.', ['occurred', 'was occurred', 'has been occurred', 'occurring'], 'occur 는 목적어가 없는 동사라 수동태를 만들지 못한다.'),
  ('The safety guidelines that were revised by the committee last spring _____ to every new employee during orientation.', ['are explained', 'is explained', 'explain', 'explaining'], '주어는 멀리 있는 guidelines(복수)다. 지침은 설명되는 쪽이라 are explained. 바로 앞 spring 을 보고 단수로 고르지 않는다.'),
  ('Mr. Soto, who joined the firm only two years ago, _____ director of the Asia-Pacific division last week.', ['was named', 'named', 'has named', 'was naming'], 'name + 사람 + 직책의 수동태 — 소토 씨가 임명된 쪽이다. 능동이라면 임명받는 사람이 목적어로 하나 더 있어야 한다.'),
)
B('문법별 — 시제',
  ('The cafeteria usually _____ lunch from 11:30 A.M. to 2:00 P.M. on weekdays.', ['serves', 'serving', 'has served', 'had served'], 'usually(보통)가 있으니 되풀이되는 일을 말하는 현재형.'),
  ('Ms. Kwon _____ the signed lease to the property manager two days ago.', ['sent', 'sends', 'has sent', 'will send'], 'two days ago 처럼 끝난 과거 시점이 있으면 과거형. 현재완료는 ago 와 함께 쓰지 않는다.'),
  ('The new parking structure behind the library _____ to the public sometime next spring.', ['will open', 'opened', 'has opened', 'was opening'], 'next spring(내년 봄)이 있으니 미래.'),
  ('The technicians _____ the air-conditioning unit right now, so the office may be warm for an hour.', ['are repairing', 'repaired', 'repair', 'have repaired'], 'right now(바로 지금) 하고 있는 일이라 현재진행형.'),
  ('Over the past five years, the company _____ its workforce from 200 to nearly 600 employees.', ['has expanded', 'expands', 'will expand', 'is expanding'], 'over the past five years(지난 5년에 걸쳐 지금까지)는 현재완료와 쓴다.'),
  ('Ms. Rivera will e-mail the agenda as soon as she _____ confirmation from all the speakers.', ['receives', 'will receive', 'received', 'receiving'], 'as soon as·when 같은 시간 접속사 뒤에서는 앞으로의 일도 현재형으로 쓴다. will 을 넣지 않는다.'),
  ('By the time the fire inspector arrived, the staff _____ all of the boxes from the hallway.', ['had removed', 'removes', 'has removed', 'will remove'], '점검관이 도착한 과거(arrived)보다 더 먼저 끝낸 일이라 과거완료 had p.p.'),
  ('The receptionist _____ the visitor log when the fire alarm sounded yesterday afternoon.', ['was updating', 'updates', 'has updated', 'is updating'], '어제 경보가 울린 그때 하고 있던 일이라 과거진행형.'),
  ('By the end of next month, Mr. Ortega _____ at the Lisbon branch for exactly twenty years.', ['will have worked', 'has worked', 'had worked', 'works'], 'by + 미래 시점 + for + 기간 → 그때가 되면 ~한 것이 된다. 미래완료 will have p.p.'),
  ("Sales of the firm's flagship printer, which _____ steadily until last spring, have begun to decline.", ['had been rising', 'have been rising', 'rise', 'will rise'], 'until last spring(지난봄까지)은 이미 끝난 때다. 그때까지 이어지던 일이라 had been -ing. 지금까지 이어지는 have been rising 은 「줄기 시작했다」와 맞지 않는다.'),
)
B('문법별 — 비교급과 최상급',
  ('The new conference room is _____ than the one on the second floor.', ['larger', 'large', 'largest', 'more large'], '뒤에 than 이 있으니 비교급. large 처럼 짧은 형용사는 -er 을 붙인다.'),
  ('The replacement battery lasts as _____ as the original one but costs much less.', ['long', 'longer', 'longest', 'length'], 'as ~ as 사이에는 원급(원래 모양)이 온다.'),
  ('Of all the applicants interviewed this week, Mr. Brandt is the _____ qualified for the position.', ['most', 'more', 'much', 'very'], 'Of all(모든 지원자 가운데)이 있고 앞에 the 가 있으니 최상급 the most.'),
  ('The updated database is _____ faster than the version the sales team used last year.', ['much', 'very', 'more', 'so'], '비교급 faster 를 강조하는 말은 much(훨씬). very 는 원급만 꾸민다.'),
  ('Requests for vacation time must be submitted no _____ than two weeks in advance.', ['later', 'late', 'latest', 'lately'], 'no later than = 늦어도 ~까지. than 앞이라 비교급이다.'),
  ('The Elm Street branch receives twice as _____ visitors as the downtown location on weekends.', ['many', 'much', 'more', 'most'], 'twice as many + 복수 명사 + as = ~의 두 배만큼 많은. visitors 는 셀 수 있어서 many, as 사이라 원급이다.'),
  ('The earlier you submit your registration form, the _____ your chances of getting a front-row seat.', ['better', 'best', 'good', 'well'], 'the + 비교급, the + 비교급 = ~할수록 더 ~하다. 앞의 The earlier 와 짝이 되는 비교급 better.'),
  ("Of the two proposals under review, the committee considers Ms. Yoon's to be the _____ practical.", ['more', 'mostly', 'much', 'very'], '둘(Of the two) 가운데 하나를 고를 때는 the + 비교급을 쓴다. very·much 는 원급·비교급을 꾸미는 말이라 the 뒤에 혼자 올 수 없다.'),
  ("The spring catalog generated higher sales than _____ other publication in the company's history.", ['any', 'all', 'most', 'those'], '비교급 + than any other + 단수 명사 = 다른 어느 것보다 ~하다. all·most 뒤에는 복수 명사가 와야 한다.'),
  ('No sooner had the clearance sale begun _____ the store ran out of the advertised laptops.', ['than', 'after', 'then', 'that'], 'No sooner A than B = A 하자마자 B 했다. sooner 가 비교급이라 짝은 than 이다.'),
)
