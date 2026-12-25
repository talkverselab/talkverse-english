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
