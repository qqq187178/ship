acXrdzVoApi={

}

function acXrdzVoApi:getAcVo()
	return activityVoApi:getActivityVo("xrdz")
end

function acXrdzVoApi:getCfg()
	require "luascript/script/config/gameconfig/xrdzCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return xrdzCfg.cfg1
	end
end

function acXrdzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXrdzVoApi:canReward()
	return false
end

function acXrdzVoApi:setTroopsData(troopsData)
	if troopsData then
		local localData=G_Json.encode(troopsData)
		local dataKey="acXrdz@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
		CCUserDefault:sharedUserDefault():setStringForKey(dataKey,localData)
		CCUserDefault:sharedUserDefault():flush()
	end
end

function acXrdzVoApi:getTroopsData()
	local tanks={{},{},{},{},{},{}}
	local hero={0,0,0,0,0,0}
	local emblemId=nil
	local planePos=nil
	local equipSkillStr=nil
	local dataKey="acXrdz@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        local troopsDataTab=G_Json.decode(localData)
        if troopsDataTab and type(troopsDataTab)=="table" and troopsDataTab.tanks then
        	tanks=troopsDataTab.tanks
        	if troopsDataTab.hero then
        		hero=troopsDataTab.hero
        	end

        	if troopsDataTab.emblemId then
        		emblemId=troopsDataTab.emblemId
        	end
        	if troopsDataTab.plane then
        		planePos=troopsDataTab.plane
        	end 
        	if troopsDataTab.sequipSkill then
        		equipSkillStr=troopsDataTab.sequipSkill
        	end
        end
    end
    return tanks,hero,emblemId,planePos,equipSkillStr
end

function acXrdzVoApi:setedTroops()
	local dataKey="acXrdz@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
		return true
	end
	return false
end

function acXrdzVoApi:showMainDialog(layerNum, closeCallFunc)
	local acTitle="activity_xrdz_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acXrdzDialog")
	local openDialog=acXrdzDialog:new(closeCallFunc)
	self.opendl = openDialog
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acXrdzVoApi:setMedalFleet(tanks,hero,troopsType,emblemId,planePos,sequipSkill,at,airShipId)
	if tanks then
        for k,v in pairs(tanks) do
            if v and v[1] and v[2] and tonumber(v[2]) then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopsType,k,tid,tonumber(v[2]))
            else
                tankVoApi:deleteTanksTbByType(troopsType,k)
            end
        end
    end
    if hero then
        heroVoApi:setAcMedalHeroList(hero)
    end

    if emblemId then
    	superEquipVoApi:setBattleEquip(troopsType,emblemId)
	end
	if planePos then
    	planeVoApi:setBattleEquip(troopsType,planePos)
	end
	if sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopsType,sequipSkill)
    end
    if at then
        AITroopsFleetVoApi:setAITroopsByType(troopsType, at)
    end
    if airShipId then
        warAirShipTroopsVoApi:setAirShipId(troopsType, airShipId)
    end
end

function acXrdzVoApi:getStageByScore(score)
	local cfg = self:getCfg()
	local dw = 1
	if score == nil then
		score = 0
	end
	local score1 = score
	for k,v in pairs(cfg.levelList) do
        if v.upNeed ~= nil and score >= v.upNeed then
            score = score - v.upNeed
            dw = dw + 1
        else
            break
        end
    end
	return dw,score1
end

function acXrdzVoApi:getRobotName(num1,num2,num3)
	local male1={"阿波","阿道","阿尔","阿姆","阿诺","阿奇","埃达","埃德","埃迪","埃尔","埃里","埃玛","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾尔","艾富","艾理","艾伦","艾略","艾谱","艾萨","艾塞","艾丝","艾文","艾西","爱得","爱德","爱迪","爱尔","爱格","爱莉","爱罗","爱曼","安得","安德","安迪","安东","安格","安纳","安其","安斯","奥布","奥德","奥尔","奥古","奥劳","奥利","奥斯","奥特","巴德","巴顿","巴尔","巴克","巴里","巴伦","巴罗","巴奈","巴萨","巴特","巴泽","柏得","柏德","柏格","柏塔","柏特","柏宜","拜尔","拜伦","班克","班奈","班尼","宝儿","保罗","鲍比","鲍伯","贝尔","贝克","贝齐","本恩","本杰","本森","比尔","比利","比其","彼得","毕维","毕夏","宾尔","波顿","波特","波文","伯顿","伯恩","伯里","伯尼"}
    local male2={"伯特","博格","布德","布拉","布莱","布赖","布兰","布朗","布雷","布里","布鲁","布伦","布尼","布兹","采尼","查德","查尔","达尔","达伦","达尼","大卫","戴夫","戴纳","丹尼","丹普","道格","得利","德博","德尔","德里","德维","德文","邓肯","狄克","迪得","迪恩","迪克","迪伦","迪姆","迪斯","蒂安","蒂莫","杜克","杜鲁","多夫","多洛","多明","尔德","尔特","范尼","菲比","菲蕾","菲力","菲利","菲兹","斐迪","费恩","费力","费奇","费兹","费滋","佛里","夫兰","弗德","弗恩","弗兰","弗朗","弗莉","弗罗","弗农","弗瑞","福特","富宾","富兰","盖尔","盖克","高达","高德","戈登","格吉","格拉","格里","格林","格罗","格纳","葛里","葛列","葛瑞","古斯","哈帝","哈乐","哈里","哈利","哈伦","哈瑞","哈威","海顿","海勒","海洛","海曼"}
    local male3={"韩弗","汉克","汉米","汉姆","汉特","赫伯","赫达","赫尔","赫瑟","亨利","华纳","霍伯","霍尔","霍根","霍华","基诺","吉伯","吉蒂","吉恩","吉罗","吉米","吉姆","吉榭","加百","加比","加尔","加菲","加里","加文","迦勒","迦利","嘉比","贾艾","贾斯","杰弗","杰克","杰奎","杰拉","杰罗","杰农","杰瑞","杰西","杰伊","捷勒","卡尔","卡萝","卡洛","卡玛","卡梅","卡斯","卡特","凯尔","凯里","凯理","凯伦","凯撒","凯斯","凯文","凯希","凯伊","康拉","康那","康奈","康斯","考伯","考尔","柯帝","柯利","科迪","科尔","科林","科兹","克拉","克莱","克劳","克雷","克里","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇里","昆廷","拉丁","拉罕","拉里","拉斯","莱德","莱姆","莱斯","赖安","兰德","兰迪","兰斯","兰特","劳伦","劳瑞"}
    
    if platCfg.platCfgDefaultLocal[G_curPlatName()]=="tw"  or (G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004") then
          male1={"阿波","阿道","阿爾","阿姆","阿諾","阿奇","埃達","埃德","埃迪","埃爾","埃裏","埃瑪","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾爾","艾富","艾理","艾倫","艾略","艾譜","艾薩","艾塞","艾絲","艾文","艾西","愛得","愛德","愛迪","愛爾","愛格","愛莉","愛羅","愛曼","安得","安德","安迪","安東","安格","安納","安其","安斯","奧布","奧德","奧爾","奧古","奧勞","奧利","奧斯","奧特","巴德","巴頓","巴爾","巴克","巴裏","巴倫","巴羅","巴奈","巴薩","巴特","巴澤","柏得","柏德","柏格","柏塔","柏特","柏宜","拜爾","拜倫","班克","班奈","班尼","寶兒","保羅","鮑比","鮑伯","貝爾","貝克","貝齊","本恩","本傑","本森","比爾","比利","比其","彼得","畢維","畢夏","賓爾","波頓","波特","波文","伯頓","伯恩","伯裏","伯尼"}
          male2={"伯特","博格","布德","布拉","布萊","布賴","布蘭","布朗","布雷","布裏","布魯","布倫","布尼","布茲","采尼","查德","查爾","達爾","達倫","達尼","大衛","戴夫","戴納","丹尼","丹普","道格","得利","德博","德爾","德裏","德維","德文","鄧肯","狄克","迪得","迪恩","迪克","迪倫","迪姆","迪斯","蒂安","蒂莫","杜克","杜魯","多夫","多洛","多明","爾德","爾特","範尼","菲比","菲蕾","菲力","菲利","菲茲","斐迪","費恩","費力","費奇","費茲","費滋","佛裏","夫蘭","弗德","弗恩","弗蘭","弗朗","弗莉","弗羅","弗農","弗瑞","福特","富賓","富蘭","蓋爾","蓋克","高達","高德","戈登","格吉","格拉","格裏","格林","格羅","格納","葛裏","葛列","葛瑞","古斯","哈帝","哈樂","哈裏","哈利","哈倫","哈瑞","哈威","海頓","海勒","海洛","海曼"}
          male3={"韓弗","漢克","漢米","漢姆","漢特","赫伯","赫達","赫爾","赫瑟","亨利","華納","霍伯","霍爾","霍根","霍華","基諾","吉伯","吉蒂","吉恩","吉羅","吉米","吉姆","吉榭","加百","加比","加爾","加菲","加裏","加文","迦勒","迦利","嘉比","賈艾","賈斯","傑弗","傑克","傑奎","傑拉","傑羅","傑農","傑瑞","傑西","傑伊","捷勒","卡爾","卡蘿","卡洛","卡瑪","卡梅","卡斯","卡特","凱爾","凱裏","凱理","凱倫","凱撒","凱斯","凱文","凱希","凱伊","康拉","康那","康奈","康斯","考伯","考爾","柯帝","柯利","科迪","科爾","科林","科茲","克拉","克萊","克勞","克雷","克裏","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇裏","昆廷","拉丁","拉罕","拉裏","拉斯","萊德","萊姆","萊斯","賴安","蘭德","蘭迪","蘭斯","蘭特","勞倫","勞瑞"}
    elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="ko" then
        male1={"알프", "알렉", "앤드", "비네", "클라", "데이", "더글", "페르", "프랜", "프레", "가브", "지오", "길버", "그레", "헤롤", "해레", "험프", "레오", "레위", "마이", "니콜", "파트", "패트", "리차", "로버", "사무", "세바", "데오", "빈센", "비비", "월레", "월리", "아그", "안겔", "비트", "엘리", "플로", "게르", "아이", "파트", "로즈", "사비", "실베", "워니", "크로", "레아", "하데", "데메", "헤르 ", "헤스 ", "헤파", "아프", "아르", "네메", "디오", "페르", "헬리", "사투", "키벨", "유피", "넵투", "불카", "포에", "포르 ", "미네", "프시", "아우", "포세", "하 ", "데메 ", "헤 ", "헤스", "헤 ", "아폴", "아프", "아르", "네메", "디", "에", "페르", "프수", "이오스", "헬리", "셀", "레토", "사투", "키", "레이", "프", "스워", "스더", "랜", "리네", "파트", "렌스", "트루", "게르", "실", "워니", "험"}

        male2={"레", "프시", "케", "불", "누스", "워", "먼", "디", "넵투", "플루", "케", "메르", "베스", "누스", "타", "레스", "톤", "나", "카", "워드", "오스", "리시", "포에", "베누", "디아", "마르", "부스", "스", "나", "나", "시", "스", "스", "에일", "라이", "헤 ", "알리", "트", "린", "리", "아", "라", "소피", "프레", "투나", "아", "르바", "세르", "로라", "토스", "이", "로", "포르", "바", "쿠", "미네", "프로", "아우", "피드", "코스", "소스", "세포", "스", "베", "디", "마르스", "쿠리", "누스", "아나", "테", "르", "스토", "파이", "스티", "로", "테", "시", "오니", "유노", "세", "우스", "유", "테르", "레", "아", "르", "벨", "네스", "레", "바", "리루", "리시", "이", "트", "롤", "오", "디", "스타", "프레", "리"}

        male3={"드", "산더", "류", "딕트", "우드", "비드", "라스", "난드", "스", "드릭", "리엘", "프리", "트", "고리", "드", "이스", "리", "르드", "스", "클", "라스", "아", "릭", "드", "트", "엘", "스찬", "도로", "트", "안", "이스", "암", "니스", "라", "스", "자베스", "렌스", "루드", "리네", "시아", "마리", "나", "스타", "드", "노스", "테나", "스 ", "테르 ", "메스", "티아", "스 ", "디테 ", "미스 ", "시스 ", "니 ", "네 ", "오스 ", "누스 ", "레", "테르 ", "누스", "누스 ", "부스 ", "투나", "르바", "케", "로라 ", "이", "데스", "르", "메스", "티아", "스", "론", "디테", "미스", "스", "소스", "로스", "포네", "케", "피", "오스", "네", "레스", "누스", "레", "디", "오", "레고", "베스", "프리", "르드", "리", "레이", "시아", "라", "베", "드", "르"}
	elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009") then
		male1={"Eden", "Uday", "Zohn", "Iris", "Leon", "Karl", "John", "Quin", "Iwan", "Zona", "Noam", "Mann", "Read", "Oria", "Juli", "Yoko", "Jose", "Zary", "Dale", "Egan", "Milo", "Gant", "Azam", "Leal", "Ewen", "Nyah", "Good", "May", "Orma", "Vico", "Dyer", "Orli", "Lee", "Kent", "Carl", "Nura", "Kyla", "Quy", "Fish", "Ivah", "Rolf", "Gale", "Rick", "Otto", "Yori", "Lyne", "Rich", "Gill", "Zaza", "Ozan", "Zack", "Vivi", "Zina", "Wall", "Berg", "Ward", "Zeus", "Goss", "Gray", "Hays", "Lake", "Fyfe", "Ora", "West", "Dye", "Evy", "Xion", "Cary", "Zion", "Yaro", "Otha", "Nix", "Vann", "Dodd", "Man", "Lea", "Iwi", "Jung", "Hart", "Dell", "Park", "Beal", "Tyus", "Amy", "Abel", "Urit", "Ugra", "Dias", "Lacy", "Cox", "Vin", "Zena", "Uma", "Yaw", "Uri", "King", "Opal", "Tuva", "Rene", "Fred", "Lara", "Rock", "Dent", "Tye", "Koch", "Kane", "Leo", "Yogi", "Eve", "Gary", "Urmi", "Orea", "Tyra", "Burr", "Fox", "Kym", "Zola", "Irma", "Vega", "Max", "Zahi", "Ive", "Fay", "Yvan", "Abe", "Volo", "Dahl", "Mark", "Izzy", "Bean", "Ewan", "Vic", "Ryon", "York", "Oron", "Ione", "Ivar", "Fynn", "Aman", "Ivo", "Oran", "Wood", "Vien", "Witt", "Linn", "Wade", "July", "Edie", "Bess", "Wise", "Tyre", "Zela", "Zak", "Paz", "Jyri", "Kirk", "Evin", "Oz", "Nora", "Dan", "Yaco", "Isai", "Fink", "Bade", "Frye", "Ion", "Kwau", "Link", "Head", "Ivey", "Iser", "Fair", "Kura", "Watt", "Ira", "Lang", "Orso", "Keen", "Viv", "Uwe", "Matt", "Ziba", "Kay", "Jack", "Ray", "Noma", "Pete", "Jean", "Ulla", "Hunt", "Kuba", "Volf", "Orla", "Rhea", "Joe", "Buzz"}

		male2={"Ynez", "Usha", "Ladd", "Hurd", "Azia", "Aza", "Lamb", "Uta", "Isis", "Kya", "Dyna", "Oren", "Noll", "Baez", "Snow", "Dutt", "Lew", "Joan", "Judd", "Bob", "Ruth", "Saul", "Hood", "Ted", "Guy", "Bart", "Mill", "Anne", "Luke", "Joel", "Sam", "Bill", "Peg", "Hutt", "Kit", "Anna", "Lyly", "Mond", "Ella", "Davy", "Evan", "Maud", "Hope", "Jane", "Tout", "Lucy", "Buck", "Vogt", "Eva", "Roy", "Dora", "Bell", "Mike", "Lena", "Toby", "Tony", "Grey", "Rhys", "Hal", "Job", "Hugh", "Wat", "Emma", "Moll", "Lynd", "More", "Lily", "Meg", "Camp", "Josh", "Bray", "Wild", "Aly", "Ben", "Fast", "Hume", "Rusk", "Holt", "Bert", "Gus", "Beck", "Whit", "Rob", "Ann", "Zia", "Burt", "Isar", "Ulan", "Bale", "Ball", "Yale", "Noa", "Pace", "Zula", "Oro", "Orlo", "Nor", "Kern", "Noe", "Kusa", "Van", "Zach", "Epps", "Gyue", "Ugo", "Bush", "Zoie", "Nomi", "Evie", "Puro", "Nyle", "Yong", "Orin", "Dean", "Yara", "Fern", "Yuri", "Roe", "Vira", "Coy", "Zita", "Uru", "Jay", "Vina", "Udo", "Lind", "Xena", "Ives", "Funk", "Finn", "Vigo", "Nola", "Cain", "Fuji", "Penn", "Ever", "Byrd", "Orel", "Wolf", "Redd", "Hawk", "Mack", "Rex", "Zeke", "Zeb", "Udit", "Able", "Katz", "Tate", "Ivy", "Conn", "Ryne", "Ezra", "Peck", "Uva", "Nya", "Zero", "Nyx", "Rice", "Hall", "Gold", "Pack", "Laws", "Zada", "Iver", "Udi", "Farr", "Una", "Land", "Kyle", "Jim", "Mayo", "Ture", "Polk", "Day", "Yael", "Jone", "Yuki", "Isa", "Ute", "Gee", "Zaki", "Ezio", "Neal", "Poe", "Yuna", "Khan", "Quim", "Yena", "Norm", "Rae", "Ware", "Winn", "Ayn", "Frey", "Neil"}


		male3={"Pugh", "Owen", "Key", "Irie", "Kuno", "Best", "Nunn", "Uria", "Vida", "Kush", "Ula", "Bury", "Lynn", "Root", "Umar", "Adam", "Yann", "Pool", "Azin", "Tom", "Aziz", "Ipo", "Kurt", "Dunn", "Burn", "Page", "Hill", "Zade", "Back", "Oved", "Mary", "Ewe", "Irit", "Zora", "Dee", "Vlad", "Howe", "Ewa", "Webb", "Kumi", "Hull", "Gage", "Ling", "Ushi", "Knox", "Turi", "Vine", "Orr", "Nona", "Nori", "Urja", "Utt", "Otis", "Nick", "Law", "Mays", "Zoe", "Earl", "Eyad", "Pike", "Maye", "Vila", "Vera", "Zeki", "Otho", "Isi", "Kerr", "Gore", "Eyal", "Will", "Sims", "Juno", "Reed", "Lysa", "Marx", "Goff", "Tam", "Oral", "Hale", "Lay", "Addy", "Zoan", "Jay", "Azad", "Ayub", "Todd", "Ori", "Juta", "Troy", "Carr", "Ufer", "Rey", "Dick", "Kemp", "Reid", "Zeno", "Long", "Glen", "Zana", "Zoey", "Orly", "Ford", "Deal", "Dana", "Urie", "Gil", "Parr", "Nuri", "Nash", "Ursa", "Lyon", "Azar", "Odom", "Zale", "Gay", "Rosa", "Uba", "Iona", "Zain", "Cash", "Fuad", "Ivan", "Duff", "Zala", "Twin", "Dane", "Bain", "Kidd", "Alva", "Zax", "Noel", "Zoya", "Rose", "Umi", "Nell", "Noah", "Drew", "Fulk", "Baer", "Eddy", "Hess", "Zaid", "Even", "Macy", "Nova", "Zac", "Kaye", "Iola", "Cyle", "Voss", "Zev", "Ring", "Vito", "Hurt", "Yana", "Kuhn", "Daly", "Hahn", "Lane", "Yule", "Irin", "Rea", "June", "Tyla", "Ull", "Pope", "Kyra", "Iram", "Yami", "Levi", "Qara", "Keys", "Orsa", "Nur", "Zea", "Mead", "Ivor", "Hare", "Hay", "Babb", "Jo", "Pate", "Bach", "Noor", "Burl", "Unna", "Levy", "Vick", "Ozzy", "Weir", "Umay", "Case", "Noga", "Isha", "Paul", "Shaw"}
    end

	if num1 > #male1 then
		num1 = num1 % #male1 + 1
	end
	if num2 > #male2 then
		num2 = num2 % #male2 + 1
	end
	if num3 > #male3 then
		num3 = num3 % #male3 + 1
	end
	local name = male1[num1]..male2[num2]..male3[num3]

	return name
end