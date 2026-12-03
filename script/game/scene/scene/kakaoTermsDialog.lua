--kakao用户协议的面板，显示在登录面板上，覆盖登录按钮，用户必须点同意才能继续游戏
kakaoTermsDialog=smallDialog:new()
function kakaoTermsDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=550
	self.dialogHeight=nil
	self.tagOffset=518
	self.strList1=
	{
		"슈퍼함대[이용약관]",
		"제1조 [목적]\n본 약관은 주식회사 HappyUniverse (이하 ‘회사’) 가 제공하는 모바일게임 서비스 이용과 관련하여 회사와 이용자 간의 권리와 의무 및 필요한 제반 사항을 규정함을 그 목적으로 합니다.",
		"제2조 [용어의 정의]\n이 약관에서 사용하는 용어의 정의는 다음과 같습니다.",
		"1. “이용자”란 회사의 약관에 동의하고 회사의 정보를 지속적으로 제공받으며 회사가 제공하는 서비스를 지속적으로 이용할 수 있는 자를 의미하고, “임시이용자”란 정식으로 “이용자”로 가입하지 아니하고 게스트로그인 모드를 이용하는 자를 의미합니다.",
		"2. “서비스”란 회사가 제공하는 모바일게임 서비스 일체를 의미합니다.",
		"3. “단말기”란 서비스를 다운로드 받거나 설치하여 사용할 수 있는 휴대폰, 스마트폰, PDA, 태블릿, 휴대용 게임기, 콘솔 게임기 등의 기기를 의미합니다.",
		"4. '애플리케이션'란 회사가 제공하는 서비스를 이용하기 위하여 제2조 제3항에서 설명한 단말기를 통해 다운로드 받거나 설치하여 사용하는 프로그램 일체를 의미합니다.",
		"5. '오픈마켓사업자'란 당사 게임을 설치하고 결제할 수 있도록 기능을 제공하는 전자상거래 업체(게임 내 결제를 제공하는 사업자 포함)를 의미합니다.(예: 구글 플레이 앱스토어, 애플 앱스토어, 티스토어, 올레마켓, 유플러스 앱마켓 등)",
		"6. '플랫폼사업자'란 당사 게임을 알리거나 이용함에 있어서 회사와 제휴하여 서비스를 제공하는 사업자를 의미합니다.(예, 카카오, 라인 등)",
		"7. '계정정보'란 이용자의 ID, 게임 회원번호, 기기정보, 별명, 프로필 사진, 친구목록 등 이용자가 회사에 제공한 일반정보 및 게임이용정보(캐릭터 정보, 아이템, 레벨 등), 이용요금 결제정보 등의 생성정보를 의미합니다. ",
		"8. '유료콘텐츠'란 이용자가 서비스를 이용함에 있어 특정한 효과 또는 효능을 향유하기 위하여 오픈마켓사업자를 통해 구매하는 온라인 콘텐츠 일체를 의미합니다.",
		"9. '무료콘텐츠'란 제2조 제8항의 유료콘텐츠를 구매하지 아니하고 이용자 간 선물이나 게임 서비스를 이용하면서 취득할 수 있는 온라인 콘텐츠 일체를 의미합니다.",
		"10. 'In-App결제(In-App Purchase)'란 애플리케이션 내에서 아이템, 게임머니 등의 유료콘텐츠 등을 구매하기 위한 결제행위를 의미합니다.",
		"11. 이 약관에서 사용하는 용어의 정의는 제2조에서 정하는 것을 제외하고는 관계법령 및 기타 일반적인 상관례에 의합니다.",
		"제3조 [약관의 효력과 변경]",
		"1. 이 약관은 회사의 웹사이트 또는 서비스 이용을 위한 애플리케이션 내에 명시하고, 이용자가 애플리케이션을 설치 및 실행하여 동의란에 체크함으로써 효력이 발생하게 됩니다.",
		"2. 이 약관에 동의하는 것은 정기적으로 해당 약관의 변경사항을 확인하는 것에 동의하는 것을 의미합니다.",
		"3. 회사는 관련 법령의 변경이나 이용자의 권리 및 의무사항을 개선하기 위해 관계 법령 또는 상관습에 위배하지 않는 범위에서 이 약관을 개정할 수 있습니다.",
		"4. 변경된 약관은 변경된 약관 적용일 7일 전에(다만, 이용자의 권리•의무에 중대한 영향을 미치는 사항에 대하여는 30일전) 회사의 웹사이트나 공식 카페, 제공하는 애플리케이션 등을 통해 이용자에게 고지하고 적용일부터 효력이 발생합니다.",
		"5. 이용자는 변경된 약관에 대해 동의하지 않을 권리가 있으며, 변경된 약관에 동의하지 않을 경우에는 애플리케이션 로그아웃 및 삭제와 함께 서비스 이용을 중단하고 탈퇴할 수 있습니다. 다만, 회사가 변경된 약관을 고지하면서 이용자에게 적용일 전까지 거부의 의사표시를 하지 않으면 약관 변경에 동의한 것으로 간주한다는 뜻을 명확히 하였음에도 불구하고 이용자가 거부의 의사표시를 하지 아니하는 경우에는 변경된 약관에 동의한 것으로 간주합니다. ",
		"제4조 [약관 외 준칙]\n이 약관에서 명시하지 아니한 사항에 대해서는 회사의 운영정책, 관계 법령 및 상관례에 의합니다.",
		"제5조 [회사의 의무]",
		"1. 회사는 관련 법령과 이 약관에서 금지하는 행위를 하지 않으며, 계속적이고 안정적으로 서비스를 제공하기 위하여 최선을 다하여 노력합니다.",
		"2. 회사는 이용자의 개인정보보호를 위한 보안의무를 게을리하지 않습니다. 단, 서비스의 특성에 따라 이용자의 별명, 사진 등 자신을 소개하는 내용이 이용자의 선택에 의해 다른 이용자에게 공개될 수 있습니다.",
		"3. 회사는 이용자로부터 제기되는 의견이나 불만이 정당하다고 객관적으로 인정될 경우에는 합리적인 기간 내에 처리하여야 합니다. 다만, 즉시 처리가 곤란한 경우에는 이용자에게 그 사유와 처리 일정을 통보하여야 합니다.",
		"4. 회사는 계속적이고 안정적인 서비스의 제공을 위하여 서비스 개선을 하던 중 설비에 장애가 생기거나 데이터 등이 멸시된 때에는 천재지변, 비상사태, 해결이 곤란한 기술적 결함 등 부득이한 사유가 없는 한 이를 수리 또는 복구하도록 최선의 노력을 다합니다.",
		"5. 회사는 개인정보보호를 위해 개인정보취급방침을 고지하고 준수합니다.",
		"제6조 [이용자의 의무]\n이용자는 회사에서 제공하는 서비스를 게임 서비스 본래의 이용목적 이외의 용도로 사용하거나 다음 각 항에 해당하는 행위를 해서는 안됩니다. 또한, 이용자는 이용약관의 수정사항을 수시로 확인하여야 합니다.",
		"1. 고객 문의, 유료콘텐츠 복구 및 환불요청, 이벤트 당첨 등으로 인해 회사에 개인정보 제공 시 실명이 아닌 정보 또는 다른 사람의 정보를 사용하거나, 허위 사실을 기재하는 행위",
		"2. 타인으로 가장하거나 타인과의 관계를 허위로 명시하는 행위, 다른 이용자의 ID 및 비밀번호를 도용, 부정하게 사용하거나, 타인의 신용카드, 유/무선전화, 은행 계좌 등을 무단으로 도용하여 유료콘텐츠를 구매하는 행위",
		"3. 회사가 제공하지 않는 서비스를 통해 유료콘텐츠 등을 타인과 거래하거나 매매하는 행위",
		"4. 회사의 서비스 및 제공된 애플리케이션을 이용하여 얻은 정보를 회사의 사전 승낙 없이 복제, 유통, 상업적 이용 또는 알려지거나 알려지지 않은 버그를 악용하여 서비스를 이용하는 행위",
		"5. 회사의 서비스 및 제공된 애플리케이션을 이용하여 자기 또는 타인에게 재산상의 이익을 발생시키는 행위",
		"6. 회사나 제3자의 지적재산권 등 기타 권리를 침해하거나 다른 이용자의 개인정보를 수집, 저장, 유포, 게시, 이용하는 행위7. 제3자를 기망하여 이득을 취하거나 회사가 제공하는 서비스를 불건전하게 이용하거나 하여, 제3자에게 피해를 주는 행위8. 회사로부터 특별한 권리를 부여 받지 않고 애플리케이션을 변경하거나 애플리케이션에 다른 프로그램을 추가 또는 삽입하거나 서버를 해킹, 역설계하거나 소스코드나 애플리케이션 데이터의 유출 및 변경, 별도의 서버를 구축하거나 웹사이트의 일부분을 임의로 변경 또는 도용하여 회사를 사칭하는 행위9. 회사의 직원이나 운영자를 가장하거나 사칭하여 또는 타인의 명의를 도용하여 글을 게시하거나 메일을 발송하는 행위",
		"10. 회사의 사전 동의 없이 광고성 정보를 전송하는 행위11. 기타 공공질서 및 미풍양속을 위반하거나 불법적, 부당한 행위 및 관계 법령에 위배되는 행위",
		"제7조 [서비스 이용 시간]\n서비스 이용은 회사의 업무상 또는 기술상 특별한 지장이 없는 한 연중무휴, 1일 24시간 운영을원칙으로 합니다. 단, 정기점검 등의 필요에 의해 회사가 정한 날이나 시간에는 서비스를 일시 중단할 수 있으며 회사는 그 시간대나 날짜를 미리 웹사이트나 애플리케이션 내에 공지합니다.",
		"제8조 [서비스 내용 및 변경]",
		"1. 회사는 새로운 게임 내용, 각종 버그 패치 등 서비스의 운영상, 기술상 또는 기획상 필요한 경우, 제공하고 있는 서비스의 전부 또는 일부를 상시적으로 수정, 추가, 폐지 등 변경할 수 있습니다. 변경될 서비스의 내용 및 제공일자 등에 대해서는 운영하는 웹사이트 또는 애플리케이션 내에 게시하여 통지합니다.",
		"2. 회사는 서비스의 운영상, 기술상, 또는 기획상 서비스를 일시 중단 또는 종료할 필요가 있는 경우 다음 각호와 같이 서비스를 일시 중단 또는 종료할 수 있습니다.",
		"① 30일전 고지 후 일시 중단하는 경우가. 기간제 유료아이템 : 일시 중단 기간만큼 기간 연장 단, 이용자의 취소/환불 요청이 있을 시 잔여기간에 해당하는 금액에 대해서만 환불.나. 비기간제 유료아이템 또는 무료 아이템 : 일시 중단 후 계속적 사용가능하며, 취소환불 불가.",
		"② 30일전 고지 후 서비스 종료하는 경우가. 기간제 유료아이템 : 잔여기간에 해당하는 금액에 대해서만 환불나. 비기간제 유료아이템 또는 무료 아이템 : 환불불가.",
		"③ 사후고지 후 서비스 일시 중단하는 경우가. 기간제 유료아이템 : 일시 중단 기간만큼 기간 연장 단, 이용자의 취소/환불 요청이 있을 시 잔여기간에 해당하는 금액에 대해서만 환불.나. 비기간제 유료아이템 또는 무료 아이템 : 일시 중단 후 계속적 사용가능하며, 취소환불 불가.",
		"④ 사후고지 후 서비스 종료하는 경우가. 기간제 유료아이템 : 잔여기간에 해당하는 금액에 대해서만 환불나. 비기간제 유료아이템 또는 무료아이템 : 종료 30일 이내 구매한 비기간제 유료 아이템에 대해서만 전액 환불조치.",
		"3. 전항에 의거 회사가 사전 예고 없이 서비스를 제한하거나 중지할 수 있는 경우는 다음 각호와 같습니다.",
		"① 전시, 사변, 천재지변 또는 국가비상사태 등 불가항력적인 사유가 있는 경우",
		"② 정전, 제반 설비의 장애 또는 이용량의 폭주 등으로 정상적인 서비스 제공에 지장이 있는 경우",
		"③ 서비스용 설비의 보수 등 공사로 인해 부득이한 경우",
		"④ 기타 회사의 제반 사정으로 서비스를 제한 및 중단할 수 밖에 없는 불가피한 경우",
		"4. 제3항에 의한 서비스 중단의 경우에는 회사가 운영하는 웹사이트나 애플리케이션 내에 지체 없이 게시하여 통지합니다. ",
		"5. 회사는 서비스가 변경되거나 중단된 원인이 회사의 고의 또는 중과실로 인한 경우를 제외하고는 서비스의 변경 및 중단으로 발생하는 문제에 대해서 책임을 지지 않습니다.",
		"제9조 [정보의 제공 및 광고 게재]",
		"1. 회사는 이용자 대상 게임 서비스에 대한 소개, 서비스 개선 등을 위한 목적으로 플랫폼사업자 및 오픈마켓사업자를 통해 취득한 정보를 사용하거나 이용자 개인에 대한 추가정보를 요구할 수 있으며, 동 요청에 대해 이용자는 플랫폼사업자나 오픈마켓사업자 또는 해당 서비스에서 추가정보의 제공을 거부할 수 있습니다.",
		"2. 회사는 본 서비스 등을 유지하기 위하여 광고를 게재할 수 있으며, 이용자는 서비스 이용 시 노출되는 광고게재에 대하여 동의합니다.",
		"3. 전항의 광고에 이용자가 참여하거나 교신 또는 거래를 함으로써 발생하는 손실과 손해에 대해서 회사는 어떠한 책임도 부담하지 않습니다.",
		"4. 회사는 이용자의 사전 동의 하에 이용자로부터 수집한 개인정보를 활용하여 제1항의 정보제공 및 제2항의 광고 등을 제공하는 경우 SMS(LMS), 스마트폰 알림(Push 알림), 메일주소 등을 활용하여 발송할 수 있으며, 이용자가 원하지 않는 경우에는 언제든지 수신을 거부할 수 있습니다",
		"제10조 [유료콘텐츠의 구매 및 이용]",
		"1. 이용자는 서비스를 사용하고 있는 단말기의 종류에 따른 각 오픈마켓사업자의 결제 운영정책에 따라 유료콘텐츠를 구매할 수 있으며, 해당 결제 정책의 차이로 인해 결제금액 한도액의 차이가 발생할 수 있습니다. 또한 유료콘텐츠의 구매대금은 오픈마켓사업자와 연계된 이동통신사나 플랫폼사업자 또는 오픈마켓사업자가 정하는 방법 및 정책에 따라 부과되며, 납부방식 역시 해당 사업자의 정책을 따릅니다.",
		"2. 게임 서비스 내에서 이용자가 구매한 유료콘텐츠는 해당 게임 서비스 애플리케이션을 다운로드 받거나 설치한 단말기에서만 이용할 수 있습니다.",
		"제11조 [In-App 결제]",
		"1. 회사의 애플리케이션은 유료콘텐츠 구매를 위한 In-App결제 기능을 포함하고 있습니다.",
		"2. 이용자는 단말기의 비밀번호 설정 기능, 오픈마켓에서 제공하는 비밀번호 설정 기능 등을 이용하여 제3자의 In-App결제를 방지하여야 하며, 회사는 이를 위하여 방송통신위원회의 권고 및 「오픈마켓모바일콘텐츠결제가이드라인」에 따라 오픈마켓이 제공하는 인증절차 등이 적용된 In-App결제를 위한 모듈, 라이브러리 등을 애플리케이션에 적용합니다.",
		"3. 이용자가 단말기 및 오픈마켓의 비밀번호 설정 기능 등을 이용하지 않거나 부주의하게 노출하여 발생하는 제3자의 In-App결제에 대하여는 회사가 어떠한 책임도 부담하지 않습니다.",
		"4. 이용자가 이동통신사의 청소년 요금제에 가입한 경우, 해당 단말기에서 In-App결제를 하면 그 내용은 법정대리인의 동의가 있는 것으로 간주합니다. ",
		"5. 이용자는 오픈마켓사업자의 정책, 방법 등에 따라 In-App결제 대금을 성실히 납부하여야 할 책임이 있으며 각 결제 수단별로 결제 한도가 부여될 수 있습니다.",
		"제12조 [청약철회 및 환불 등]",
		"1. 이용자가 구매한 유료콘텐츠의 경우에는 계약체결일 또는 유료콘텐츠 이용가능일로부터 7일 이내에 별도의 수수료 없이 청약철회(구매취소)를 할 수 있습니다. 단, 선물 및 이벤트 등 회사나 제3자로부터 무상으로 제공받은 유료콘텐츠 또는 청약철회 요청 당시 이미 사용하였거나 사용한 것으로 간주되는 유료콘텐츠 등 이에 준하는 특성을 가진 일부 유료콘텐츠에 대하여는 「전자상거래등에서의소비자보호에관한법률」 제17조 제2항 제2호 내지 제3호 및 「콘텐츠산업진흥법」 제27조 제1항에 따라 청약철회(구매취소)가 제한될 수 있습니다. 이 경우 회사는 이용자에 대하여 해당 유료콘텐츠 구매 시 고지하는 등 관련 법률에서 정한 바에 따른 조치를 취하기로 합니다.",
		"2. 이용자가 회사의 고의 또는 중대한 과실에 따른 귀책사유로 인하여 구매한 유료콘텐츠를 이용하지 못하는 경우, 동일한 유료콘텐츠를 무상으로 제공하거나 해당 구매 금액을 계약체결일(구매일)에 관계없이 전액 환불합니다. 다만 서비스를 중단하는 경우에는 제8조 제2항에 의하여 처리합니다.",
		"3. 환불은 납부 확인이 된 경우에 한해 신청일로부터 3영업일 이내 구매한 결제수단으로 환불함을 원칙으로 합니다. 단, 서비스를 사용하고 있는 단말기의 운영체제 종류에 따라 각 오픈마켓사업자의 환불 운영정책이 적용될 수 있으며, 자세한 환불 신청 절차는 회사 웹사이트 또는 애플리케이션 내에 공지된 바에 따릅니다. 또한 환불이 된 대가에 따라 게임 내 유료콘텐츠는 해당 환불된 금액만큼 차감 반영합니다.",
		"4. 유료콘텐츠를 개봉(예: 보관함에서 이동시킨 경우 등)하거나 사용하기 버튼을 클릭한 경우에는 이용자가 사용 의사를 밝힌 것으로 판단할 수 있으며, 또한 전체 혹은 일부 사용으로 인하여 게임 서비스 내에서 구매할 수 있는 기본 단위가 훼손되었을 시에도 회사는 이용자가 사용 의사를 밝힌 것으로 판단합니다. 또한 메시지함 및 선물함 등 유료콘텐츠의 송수신과 관련된 화면에서 수락 등의 동의 과정을 거친 경우 이는 이용자가 사용 의사를 밝힌 것으로 판단합니다. 해당 사항은 고객의 의도와 상이하게 타인을 통해 구매되었을 경우도 포함합니다.",
		"5. 이용자가 실제 정상적인 구매내역이 기록되는 이용대금의 결제를 통하지 않고 게임 서비스 중에 보상으로 취득하거나, 회사가 내부 이벤트 혹은 외부 제휴 이벤트 등을 통하여 지급한 콘텐츠는 환불되지 않습니다.",
		"6. 청약철회 및 환불 등을 요구할 경우에는 회사 고객센터 또는 회사가 지정한 위탁업체에 별도의 개인정보 취급에 대한 동의 과정을 거친 후 회사의 구매내역 확인에 의해 진행되며, 이 과정 중 플랫폼사업자, 오픈마켓사업자를 통해 구매내역을 확인하는 절차를 거친 다음 진행됩니다. 회사는 이 과정 중에서 이용자의 정당한 청약철회 사유를 확인하기 위해 이용자에게서 제공받은 정보를 통해 이용자에게 연락하여 정확한 사실 확인을 할 수 있으며, 추가적으로 증빙을 요구할 수 있습니다.(예: 플랫폼사업자에 등록된 개인정보, 오픈마켓사업자의 구매 또는 결제내역, 고객의 의도와 상이하게 타인을 통해 구매되었다는 것을 확인할 수 있는 서류<예: 가족관계 증명서> 등)",
		"7. 다음과 같은 경우 유료콘텐츠의 청약철회가 제한되며 회사는 청약철회가 제한되는 유료콘텐츠에 대해서 In-App결제 전에 청약철회가 제한됨을 표시합니다.",
		"① 구매 후 즉시 사용이 시작되거나 즉시 애플리케이션에 적용되는 유료콘텐츠의 경우",
		"② 추가적인 혜택이 제공되는 유료콘텐츠에서 해당 추가 혜택이 사용된 경우",
		"③ 묶음형으로 판매된 유료콘텐츠의 일부가 사용된 경우",
		"④ 개봉행위를 사용으로 볼 수 있거나 개봉 시 효용이 결정되는 캡슐형/확률형 유료콘텐츠의 경우",
		"8. 애플리케이션에서 판매되는 유료콘텐츠를 미성년자가 법정대리인의 동의 없이 In-App결제한 경우, 미성년자 또는 법정대리인은 In-App결제를 취소할 수 있습니다. 단, 미성년자의 In-App결제가 법정대리인으로부터 처분을 허락 받은 재산의 범위 내인 경우 또는 미성년자가 사술 등을 사용하여 성년자로 믿게 한 때에는 취소가 제한됩니다. 유료콘텐츠의 구매자가 미성년자인지 여부는 In-App결제가 진행된 단말기 또는 신용카드 등 결제수단의 명의자를 기준으로 판단됩니다. 결제취소를 요청하시는 경우 회사의 필요에 따라 미성년자 및 법정대리인을 증명할 수 있는 서류를 제출하여야 합니다.",
		"9. 선물하기 기능을 통하여 이루어진 In-App결제에 대하여는 구매한 유료콘텐츠에 하자가 있는 경우를 제외하고는 원칙적으로 결제취소 및 환급이 불가하며, 유료콘텐츠의 하자로 인한 환급은 선물을 보낸 이용자에 한하여 가능합니다.",
		"10. 애플리케이션 다운로드 또는 네트워크 서비스를 이용하여 발생되는 요금(예: 통화료, 데이터 통화료 등)은 환불 대상에서 제외될 수 있습니다.",
		"제13조 [과오금의 환불]",
		"1. 회사의 귀책사유로 과오금이 발생한 경우 과오금을 이용자에게 환불합니다. 단, 이용자의 귀책사유로 과오금이 발생한 경우에는 회사가 과오금을 환불하는 데 소요되는 비용을 합리적인 범위 내에서 이용자에게 부담하도록 할 수 있습니다. ",
		"2. 환불절차는 오픈마켓사업자가 제공하는 방식을 따릅니다. 따라서 과오금이 발생한 경우, 이용자는 원칙적으로 오픈마켓사업자에 대하여 환급을 요청하거나, 추가 결제를 하여야 합니다. 단, 회사는 오픈마켓사업자의 정책, 시스템에 따라 가능한 경우 회사가 오픈마켓사업자를 대신하여 위와 같은 절차를 대행할 수도 있습니다.",
		"제14조 [계약 해지 및 서비스 이용 중지 등]",
		"1. 이용자는 언제든지 서비스 이용을 원하지 않는 경우, 회원탈퇴를 통해 계약을 해지할 수 있습니다. 탈퇴는 즉시 처리되며 탈퇴 시 이용자가 보유한 콘텐츠 정보는 모두 삭제되어 복구가 불가능합니다. ",
		"2. 회사는 이용자가 다음 각 호의 사유에 해당하는 행위를 한 경우, 이용계약을 해지하거나 또는 기간을 정하여 서비스 이용을 중지할 수 있습니다.① 서비스 신청 시에 허위 내용을 등록한 경우 ② 서비스 운영을 고의로 방해한 경우③ 타인의 서비스 아이디 및 비밀번호를 도용한 경우 ④ 서비스의 안정적 운영을 방해할 목적으로 다량의 정보를 전송하거나 광고성 정보를 전송하는 경우⑤ 회사 및 이용자에게 피해를 유발시키는 바이러스 프로그램 등을 유포하는 경우⑥ 기타 제6조 이용자의 주요 의무 항목을 위배하여 회사의 서비스에 지장을 초래하는 모든 경우",
		"3. 전항의 규정에 따라 이용계약을 해지하거나 중단하는 경우 이용자는 다운로드 받은 콘텐츠를 사용할 수 없으며, 기 지급한 콘텐츠 구매 대금 및 데이터 통화료, 월정액 서비스 이용료 등을 반환 받을 수 없습니다.",
		"제15조 [손해배상]",
		"1. 회사는 회사가 제공하는 무료 서비스 이용과 관련하여 회사의 고의나 중과실에 의해 이용자에게 발생한 손해에 대해서만 그 손해를 배상합니다.",
		"2. 회사가 제3자와 제휴 계약을 맺고 이용자에게 개별서비스를 제공함에 있어 이용자가 제3자의 이용약관에 동의를 한 뒤 개별서비스 제공자의 귀책 사유로 인해 손해가 발생할 경우 관련 손해에 대해서는 제3자가 책임을 집니다.",
		"3. 이용자가 서비스를 이용함에 있어 행한 불법행위나 이 약관 위반행위로 인하여 회사가 당 이용자 이외에 제3자로부터 손해배상 청구 또는 소송을 비롯한 각종 이의제기를 받는 경우, 당 이용자는 자신의 책임과 비용으로 회사를 면책시켜야 하며, 회사가 면책되지 못하는 경우 당 이용자는 그로 인해 회사에 발생한 모든 손해를 배상할 책임이 있습니다.",
		"제16조 [면책]",
		"1. 회사는 전시, 사변, 천재지변, 국가비상사태, 해결이 곤란한 기술적 결함 기타 불가항력적 사유로 서비스를 제공할 수 없는 경우에는 책임이 면제됩니다.",
		"2. 회사는 이용자의 귀책사유로 인한 서비스의 중지/이용장애에 대하여 책임을 지지 아니하며, 회사는 기간 통신 사업자 등이 전기통신서비스 등을 중지하거나 정상적으로 제공하지 아니하여 이용자에게 손해가 발생한 경우에 대해서는 책임이 면제됩니다.",
		"3. 회사는 사전에 공지되거나 긴급하게 실시된 서비스용 설비의 보수, 교체, 정기점검, 공사 등 부득이한 사유로 서비스가 중지되거나 장애가 발생한 경우에 대해서 회사의 고의 또는 중대한 과실이 없는 한 책임이 면제됩니다.",
		"4. 회사는 이용자가 서비스를 이용하여 기대하는 점수, 순위 등을 얻지 못한 것에 대하여 책임을 지지 않으며 서비스에 대한 취사 선택 또는 이용으로 발생하는 손해 등에 대해서는 회사의 고의 또는 중대한 과실이 없는 한 책임이 면제됩니다.",
		"5. 회사는 무료로 제공되는 서비스 이용과 관련하여 회사의 고의 또는 중대한 과실이 없는 한 책임을 지지 않습니다.",
		"6. 회사는 이용자의 게임상 경험치, 등급, 아이템, 게임상 머니 등의 손실에 대하여 회사의 고의 또는 중대한 과실로 인한 경우를 제외하고 책임을 지지 않습니다.",
		"7. 회사는 이용자가 본인의 개인정보 등(계정정보 포함)을 변경하여 얻는 불이익 및 정보상실에 대해서 회사의 고의 또는 중대한 과실이 없는 한 일체 책임을 지지 않습니다",
		"8. 회사는 이용자의 단말기 환경으로 인하여 발생하는 제반 문제 또는 회사의 귀책사유가 없는 네트워크 환경으로 인하여 발생하는 문제에 대해서 책임을 지지 않습니다.",
		"9. 회사는 이용자 상호간 또는 이용자와 제3자 간에 서비스를 매개로 발생한 분쟁에 대해 개입할 의무가 없으며 이로 인한 손해를 배상할 책임도 없습니다.",
		"10. 회사는 관련 법령, 정부 정책 등에 따라 게임서비스 또는 회원에 따라 게임 서비스 이용시간 등을 제한할 수 있으며, 이러한 제한사항 및 제한에 따라 발생하는 게임 서비스 이용 관련 제반사항에 대해서는 책임이 면제됩니다.",
		"11. 회사는 ”임시이용자”가 정식으로 “이용자”로 가입하지 아니하고 회사의 서비스를 이용함에 따라 발생될 수 있는 모든 문제에 대하여 책임을 지지 아니합니다.  “임시이용자”로 서비스를 이용하는 경우 다음 각호의 사유가 발생시 서비스 이용기록 및 거래기록이 삭제되거나 기록을 확인할 수 없는 문제가 발생할 수 있습니다. 또한, 제3자가 “임시이용자”의 단말기 정보를 부정하게 조작, 이용하여 서비스를 이용함에 따른 결과에 대하여도 회사는 책임을 지지 않습니다. 	1. 모바일 기기를 변경한 경우	2. 모바일 기기를 개조하거나 초기화한 경우	3. 모바일 기기에서 어플리케이션 등 콘텐츠를 삭제한 경우",
		"제17조 [테스트 목적 게임서비스에 대한 특례]",
		"1. 회사는 새로운 게임 서비스를 정식으로 상용화하기 전에 이용자들을 대상으로 일정 기간 테스트 목적의 게임 서비스(이하 “CBT”라 합니다)를 제공할 수 있습니다.",
		"2. CBT는 해당 게임 서비스의 안정성 등을 위해 게임 데이터의 변경, 추가, 삭제 등이 실시될 수 있으며, 이와 관련하여 복구, 이용시간 연장, 손해배상 등 일체의 보상은 진행되지 아니합니다. 또한 CBT 기간 동안 이용자가 취득한 아이템, 게임머니, 캐릭터 등은 기간 종료 후 초기화됩니다.",
		"3. CBT 진행 중 예상치 못한 문제가 발생할 경우에는 회사는 사전 통지 없이 CBT를 중단할 수 있습니다.",
		"4. CBT 기간은 회사의 웹사이트 또는 애플리케이션을 통해 공지합니다.",
		"5. 이 약관의 전반적인 내용과 본 조항의 내용이 해석상 상호 충돌하는 경우에는 본 조항의 내용을 우선하여 적용합니다.",
		"제18조 [재판권 및 준거법]",
		"1. 이 약관에 명시되지 않은 사항이 관계법령에 규정되어 있을 경우에는 해당 규정에 따릅니다.",
		"2. 서비스 이용으로 발생한 분쟁에 대해 소송이 제기되는 경우 법령에 정한 절차에 따른 법원을 관할 법원으로 합니다.",
		"3. 회사와 이용자간에 제기된 소송에는 대한민국법을 적용합니다.",
		"<부칙>\n본 약관은 2018년 03월 31일부터 시행됩니다.",
	}
	self.strList2=
	{
		"[개인정보취급방침]",
	"(주) Happy Universe는 (이하 '회사'는) 고객님의 개인정보를 중요시하며, '정보통신망 이용촉진 및 정보보호' 관한 법률을 준수하고 있습니다. 회사는 개인정보취급방침을 통하여 고객님께서 제공하시는 개인정보가 어떠한 용도와 방식으로 이용되고 있으며, 개인정보보호를 위해 어떠한 조치가 취해지고 있는지 알려드립니다. 회사는 개인정보취급방침을 개정하는 경우 웹사이트 공지사항(또는 개별공지)을 통하여 공지할 것입니다. 개인정보취급방침은 다음과 같은 내용을 담고 있습니다.",
	"1. 수집하는 개인정보 항목 및 수집방법회사는 회원가입, 고객상담, 각종 서비스 제공 등을 위해 아래와 같은 개인정보를 수집하고 있습니다.(1) 수집항목이메일 계정, 게임 이용기록, 접속 로그, 접속 IP 정보 ,결제기록, 게임버전(2) 개인정보 수집방법회사는 게임 구매 후 최초 실행 시, 게임 이용 중, 네트워크 접속, 경품 행사 응모 , 배송 요청 등으로 개인정보를 수집합니다.",
	"2. 개인정보의 수집 및 이용목적 회사는 수집한 개인정보를 다음의 목적을 위해 활용합니다.(1)서비스 제공에 관한 계약 이행 및 서비스 제공에 따른 요금정산콘텐츠제공 , 구매 및 요금 결제 , 물품배송 또는 청구지 등 발송, 본인인증(2)회원 관리회원제 서비스 이용에 따른 본인확인, 개인식별, 불량회원의 부정 이용방지와 비인가 사용방지, 가입의사 확인, 만14세 미만 아동 개인정보 수집 시 법정 대리인 동의여부 확인, 추후 법정 대리인 본인확인, 분쟁 조정을 위한 기록보존, 불만처리 등 민원처리, 고지사항 전달(3)마케팅 및 광고에 활용신규 서비스 개발 및 맞춤 서비스 제공, 통계학적 특성에 따른 서비스 제공 및 광고 게재, 서비스의 유효성 확인, 이벤트 및 광고성 정보 제공, 접속빈도 파악, 회원의 서비스이용에 대한 통계",
	"3. 개인정보의 보유 및 이용기간 원칙적으로, 개인정보 수집 및 이용목적이 달성된 후에는 해당 정보를 지체 없이 파기합니다. 단, 관계법령의 규정에 의하여 보존할 필요가 있는 경우 회사는 아래와 같이 관계법령에서 정한 일정한 기간 동안 회원정보를 보관합니다.(1)보존 항목회사는 “1. 수집하는 개인정보 항목 및 수집방법” 중 “(1) 수집항목”의 내용모두를 보존 합니다.(2)관계법령에 의한 정보보유 사유상법, 전자상거래 등에서의 소비자보호에 관한 법률 등 관계법령의 규정에 의하여 보존할 필요가 있는 경우 회사는 관계법령에서 정한 일정한 기간 동안 회원정보를 보관합니다. 이 경우 회사는 보관하는 정보를 그 보관의 목적으로만 이용하며 보존기간은 아래와 같습니다.계약 또는 청약철회 등에 관한 기록보존 이유 : 전자상거래 등에서의 소비자보호에 관한 법률보존 기간 : 5년 대금결제 및 재화 등의 공급에 관한 기록보존 이유 : 전자상거래 등에서의 소비자보호에 관한 법률보존 기간 : 5년 소비자의 불만 또는 분쟁처리에 관한 기록보존 이유 : 전자상거래 등에서의 소비자보호에 관한 법률보존 기간 : 3년 본인확인에 관한 기록보존 이유 : 정보통신 이용촉진 및 정보보호 등에 관한 법률보존 기간 : 6개월 방문에 관한 기록보존 이유 : 통신비밀보호법보존 기간 : 3개월",
	"4. 개인정보의 파기절차 및 방법 회사는 원칙적으로 개인정보 수집 및 이용목적이 달성된 후에는 해당 정보를 지체없이 파기합니다. 파기절차 및 방법은 다음과 같습니다.파기절차이용자가 회원가입 등을 위해 입력한 정보는 목적이 달성된 후 별도의 DB로 옮겨져(종이의 경우 별도의 서류함) 내부 방침 및 기타 관련 법령에 의한 정보보호 사유에 따라(보유 및 이용기간 참조)일정 기간 저장된 후 파기됩니다. 동 개인정보는 법률에 의한 경우가 아니고서는 보유되는 이외의 다른 목적으로 이용되지 않습니다.(2)파기방법종이에 출력된 개인정보는 분쇄기로 분쇄하거나 소각을 통하여 파기합니다.전자적 파일 형태로 저장된 개인정보는 기록을 재생할 수 없는 기술적 방법을 사용하여 삭제합니다.",
	"5. 개인정보 제공회사는 이용자의 개인정보를 원칙적으로 외부에 제공하지 않습니다. 다만, 아래의 경우에는 예외로 합니다.(1) 이용자들이 사전에 동의한 경우(2) 법령의 규정에 의거하거나, 수사 목적으로 법령에 정해진 절차와 방법에 따라 수사기관의 요구가 있는 경우",
	"6. 수집한 개인정보의 위탁 회사는 고객님의 동의없이 고객님의 정보를 외부 업체에 위탁하지 않습니다. 향후 그러한 필요가 생길 경우, 위탁 대상자와 위탁 업무 내용에 대해 고객님에게 통지하고 필요한 경우 사전 동의를 받도록 합니다.",
	"7. 개인정보를 자동으로 수집하는 장치의 설치•운영 및 그 거부에 관한 사항고객님의 개인정보를 자동으로 수집하는 장치를 설치, 운용할 수 있습니다. 사용 목적은 고객님의 접속 빈도나 방문 시간 등을 분석, 각종 이벤트 참여 정도 및 방문 회수 파악 등 있습니다. 고객님은 수집하는 장치에 대한 선택권을 가지고 있습니다. 따라서 고객님은 설정함으로써 모든 장치를 허용하거나, 저장될 때마다 확인을 거치거나 모든 장치의 저장을 거부할 수도 있습니다",
	"8. 이용자 및 법정대리인의 권리와 그 행사방법이용자 및 법정 대리인은 언제든지 등록되어 있는 자신 혹은 당해 만 14세 미만 아동의 개인정보를 조회하거나 수정할 수 있으며 가입해지를 요청할 수도 있습니다. 이용자가 미성년자인지 아닌지 여부는 유료서비스 결제가 진행된 단말기 등 결제수단의 명의자를 기준으로 판단합니다.",
	"9. 개인정보에 관한 민원서비스 회사는 고객의 개인정보를 보호하고 개인정보와 관련한 불만을 처리하기 위하여 아래와 같이 관련 부서 및 개인정보관리책임자를 지정하고 있습니다.",
	"개인정보 관리부서\n- 부서명 : Happy Universe모바일 사업부\n- 연락처 : battleship@happyuniverse.com \n- 업무시간 : 월요일 ~ 금요일 (10:00~17:00) 토/일/공휴일 휴무 고객님은 회사의 서비스를 이용하시며 발생하는 모든 개인정보보호 관련 민원을 개인정보관리책임자 혹은 담당부서로 신고하실 수 있습니다. 회사는 이용자들의 신고사항에 대해 신속하게 충분한 답변을 드릴 것입니다.\n기타 개인정보침해에 대한 신고나 상담이 필요하신 경우에는 아래 기관에 문의하시기 바랍니다.\n- 개인정보침해신고센터 (http://privacy.kisa.or.kr / 118)\n- 개인정보분쟁조정위원회 (http://www.kopico.or.kr / 02-405-5150)\n- 정보보호마크인증위원회 (http://www.eprivacy.or.kr / 02-550-9531~2)\n- 대검찰청 인터넷범죄수사센터 (http://www.spo.go.kr / 02-3480-3571)\n- 경찰청 사이버테러대응센터 (http://www.ctrc.go.kr / 02-393-9112)",


			}
	return nc
end

function kakaoTermsDialog:init(layerNum,showCheckBox)
	self.layerNum=layerNum
	self.showCheckBox=showCheckBox
	self:show()
	self.dialogLayer=CCLayer:create()

	local function nilFunc()
	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:switchToCheck()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function kakaoTermsDialog:switchToTerm(type)
	if(self.bgLayer)then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.lbList={}
	local length=#self["strList"..type]
	for i=1,length do
		local align
		if(i==1)then
			align=kCCTextAlignmentCenter
		else
			align=kCCTextAlignmentLeft
		end
		local lb=GetTTFLabelWrap(self["strList"..type][i],22,CCSizeMake(self.dialogWidth - 50,0),align,kCCVerticalTextAlignmentCenter)
		lb:setAnchorPoint(ccp(0,0))
		lb:setPosition(ccp(5,0))
		table.insert(self.lbList,lb)
	end

	self.dialogHeight = 700
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local titleLb=GetTTFLabel("주의",30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height-5))
	dialogBg:addChild(titleLb,1)
	
	local titleStr="주의"

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth - 40,self.dialogHeight - 220),nil)
	tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	tv:setPosition(ccp(20,110))
	tv:setMaxDisToBottomOrTop(80)
	self.bgLayer:addChild(tv)

	local function onBack()
		self:switchToCheck()
	end
	local backItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onBack,2,getlocal("confirm"),25)
	local backBtn=CCMenu:createWithItem(backItem)
	backBtn:setPosition(ccp(self.dialogWidth/2,60))
	backBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	dialogBg:addChild(backBtn)
end

function kakaoTermsDialog:switchToCheck()
	if(self.bgLayer)then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.dialogHeight = 500
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

	local titleLb=GetTTFLabel("이용약관 및 개인정보 취급방침",30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height-5))
	dialogBg:addChild(titleLb,1)

	self.checkBoxList={}
	self.uncheckBoxList={}
	self.agreeList={}
	local capInSet = CCRect(20, 20, 10, 10);
	local posY=self.dialogHeight - 120
	local posX
	if(self.showCheckBox)then
		posX=self.dialogWidth/2 + 70
	else
		posX=self.dialogWidth/2
	end
	local function onView1()
		self:switchToTerm(1)
	end
	local item1=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",onView1,2,"게임이용약관",20)
	local btn1=CCMenu:createWithItem(item1)
	btn1:setPosition(ccp(posX,self.dialogHeight - 180))
	btn1:setTouchPriority(-(self.layerNum-1)*20-2)
	dialogBg:addChild(btn1)

	local function onView2()
		self:switchToTerm(2)
	end
	local item2=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",onView2,2,"개인정보취급방침",20)
	local btn2=CCMenu:createWithItem(item2)
	btn2:setPosition(ccp(posX,self.dialogHeight - 300))
	btn2:setTouchPriority(-(self.layerNum-1)*20-2)
	dialogBg:addChild(btn2)
	
	if(self.showCheckBox)then
		local function onSelect1()
			self:checkBoxSelect(1)
		end
		local checkBox1=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",onSelect1)
		checkBox1:setTouchPriority(-(self.layerNum-1)*20-2)
		checkBox1:setPosition(ccp(100,self.dialogHeight - 180))
		checkBox1:setVisible(false)
		self.checkBoxList[1]=checkBox1
		dialogBg:addChild(checkBox1)
		
		local uncheckBox1=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",onSelect1)
		uncheckBox1:setTouchPriority(-(self.layerNum-1)*20-2)
		uncheckBox1:setPosition(ccp(100,self.dialogHeight - 180))
		self.uncheckBoxList[1]=uncheckBox1
		dialogBg:addChild(uncheckBox1)

		local function onSelect2()
			self:checkBoxSelect(2)
		end
		local checkBox2=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",onSelect2)
		checkBox2:setTouchPriority(-(self.layerNum-1)*20-2)
		checkBox2:setPosition(ccp(100,self.dialogHeight - 300))
		checkBox2:setVisible(false)
		self.checkBoxList[2]=checkBox2
		dialogBg:addChild(checkBox2)

		local uncheckBox2=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",onSelect2)
		uncheckBox2:setTouchPriority(-(self.layerNum-1)*20-2)
		uncheckBox2:setPosition(ccp(100,self.dialogHeight - 300))
		self.uncheckBoxList[2]=uncheckBox2
		dialogBg:addChild(uncheckBox2)
	end

	local function onConfirm()
        CCUserDefault:sharedUserDefault():setIntegerForKey("gameHasShown",1)
		CCUserDefault:sharedUserDefault():flush()
		self:close()
	end
	self.confirmItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onConfirm,2,getlocal("agreeTTF"),25)
	local confirmBtn=CCMenu:createWithItem(self.confirmItem)
	confirmBtn:setPosition(ccp(self.dialogWidth/2,60))
	confirmBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	dialogBg:addChild(confirmBtn)
	if(self.showCheckBox)then
		self.confirmItem:setEnabled(false)
	end
end

function kakaoTermsDialog:checkBoxSelect(index)
	if(self.agreeList[index]==true)then
		self.agreeList[index]=false
		self.checkBoxList[index]:setVisible(false)
		self.uncheckBoxList[index]:setVisible(true)
	else
		self.agreeList[index]=true
		self.checkBoxList[index]:setVisible(true)
		self.uncheckBoxList[index]:setVisible(false)
	end
	if(self.agreeList[1]==true and self.agreeList[2]==true)then
		self.confirmItem:setEnabled(true)
	else
		self.confirmItem:setEnabled(false)
	end
end

function kakaoTermsDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return #self.lbList
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=self.lbList[idx+1]:getContentSize()
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		cell:addChild(self.lbList[idx+1])
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function kakaoTermsDialog:dispose()
	eventDispatcher:dispatchEvent("kakao.terms.dialogClose")
end