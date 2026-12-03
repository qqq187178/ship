require("luascript/script/config/gameconfig/seaDrillWarCfg")

seaDrillWarVoApi={
    curState = nil,--当前状态，1:未开始演习，2:正在选择舰船，3:正在选择海区，4:已开始演习，5:已匹配到对手，6:已挑战成功但未选择事件，7:已完成

    curShip = nil,--当前选择舰队
    curShipList = nil,--当前随机的待选择舰队
    curSea = nil,--当前选择海区
    curSeaLv = nil,--当前海区等级
    curWin = nil,--当前胜利场次
    curLose = nil,--当前失败场次
    curBuyTimes=nil,--当前已购买失败场次
    curScore = nil,--当前场次积分
    curEnemy = nil,--当前匹配到的敌人
    curEvents = nil,--当前待选择的事件

    p1 = nil,--勋章数量
    p2 = nil,--升级道具数量

    personRank = nil,--个人排行榜
    allianceRank = nil,--军团排行榜
    myRank = nil, -- 我的名次
    myAllianceRank = nil, -- 我的军团名次
    myAllianceScore = nil, -- 我的军团积分

    task = nil,--任务列表
    shopList = nil,--商店已购买次数
    shopLastRefresh = nil,--商店上次刷新时间

    zgTimes = nil, -- 直购礼包购买次数
    lqTimes = nil, -- 直购礼包领奖次数

    joinflag = nil, -- 开始后加入军团
    ulevelflag = nil, -- 开始后玩家达到等级
    alevelflag = nil, -- 开始后军团达到等级

    st = nil, -- 开始时间
    et = nil, -- 结束时间

    eventPool = nil, -- 替换事件随机池
    reportr = nil, -- 上一场战斗结果
    curLife = nil, -- 当前生命

    buff = nil, -- buff信息
    eidx = nil, -- 当前已选择事件
    prescore = nil, -- 上一场战斗得分

    curTab = nil,

    init = nil
}


--——————————————————————数据管理————————————————————————————
function seaDrillWarVoApi:clear()
    self.curState = nil
    self.curShip = nil
    self.curShipList = nil
    self.curSea = nil
    self.curSeaLv = nil
    self.curWin = nil
    self.curLose = nil
    self.curBuyTimes = nil
    self.curScore = nil
    self.curEnemy = nil
    self.curEvents = nil
    self.p1 = nil
    self.p2 = nil
    self.personRank = nil
    self.allianceRank = nil
    self.myRank = nil
    self.myAllianceRank = nil
    self.myAllianceScore = nil
    self.task = nil
    self.shopList = nil
    self.shopLastRefresh = nil
    self.zgTimes = nil
    self.lqTimes = nil
    self.joinflag = nil
    self.alevelflag = nil
    self.ulevelflag = nil
    self.st = nil
    self.et = nil
    self.eventPool = nil
    self.reportr = nil
    self.curLife = nil
    self.buff = nil
    self.eidx = nil
    self.prescore = nil
    self.curTab = 1
end

function seaDrillWarVoApi:initFalseData()
    self.curState = 4
    self.curShip = {{"a20115",1000},{"a20125",1000},{"a20155",1000},{"a20125",1000},{"a20155",1000},{"a20115",1000}}
    -- self.curShip = {}
    self.curShipList = {"a20115","a20125","a20155"}
    self.curSea = 1
    self.curSeaLv = {1,1,1,1,1,1}
    self.curWin = 0
    self.curLose = 1
    self.curBuyTimes = 0
    self.curScore = 0
    self.curEnemy = {
        {name="玩家名字七个字",pic=1,bpic="",apic="",score=10,area={"ar2",1},troops={{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}},npc=true,param={10,39,21}},
        {name="玩家名字七个字",pic=1,bpic="",apic="",score=10,area={"ar6",1},troops={{"a20155",1000},{"a20155",1000},{"a20155",1000},{"a20155",1000},{"a20155",1000},{"a20155",1000}},npc=true,param={11,40,22}},
    }
    self.curEvents = "eg2"
    self.p1 = 0
    self.p2 = 0
    self.personRank = {
        {"玩家名字七个字",100,1,"","",1,1,{{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}}},
        {"玩家名字七个字",100,1,"","",1,1,{{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}}},
        {"玩家名字七个字",100,1,"","",1,1,{{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}}},
        {"玩家名字七个字",100,1,"","",1,1,{{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}}},
        {"玩家名字七个字",100,1,"","",1,1,{{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000},{"a20115",1000}}},
    }
    self.allianceRank = {
        {"军团名字七个字",300,10},
        {"军团名字七个字",300,10},
        {"军团名字七个字",300,10},
        {"军团名字七个字",300,10},
        {"军团名字七个字",300,10},
    }
    self.myRank = 0
    self.myAllianceRank = 0
    self.myAllianceScore = 0
    self.task = {t1={1,0,0},t2={1,0,0},t3={1,0,0},t4={1,0,0}}
    self.shopList = {i1=0,i2=0,i3=0,i4=0,i5=0,i6=0,i7=0,i8=0,i9=0,i10=0,i11=0,i12=0,i13=0,i14=0,i15=0,i16=0,i17=0,i18=0,i19=0,i20=0,i21=0,i22=0,i23=0,i24=0,i25=0,i26=0,i27=0,i28=0}
    self.shopLastRefresh = base.serverTime - base.serverTime % (30*86400)
    self.zgTimes = {}
    self.lqTimes = {}
    self.joinflag = false
    self.ulevelflag = false
    self.alevelflag = false
    self.st = nil
    self.et = nil
    self.eventPool = nil
    self.reportr = false
    self.curLife = 3
    self.buff = nil
    self.eidx = nil
    self.init = true
    self.prescore = 0
    self.curTab = 1
end

function seaDrillWarVoApi:onRefreshData(data)
    if self.init == nil then
        self.curState = 0
        self.curShip = {}
        self.curShipList = {}
        self.curSea = 0
        self.curSeaLv = {1,1,1,1,1,1}
        self.curWin = 0
        self.curLose = 0
        self.curBuyTimes = 0
        self.curScore = 0
        self.curEnemy = {}
        self.curEvents = {}
        self.p1 = 0
        self.p2 = 0
        self.personRank = {}
        self.allianceRank = {}
        self.myRank = 0
        self.myAllianceRank = 0
        self.myAllianceScore = 0
        self.task = {}
        self.shopList = {}
        self.shopLastRefresh = 0
        self.zgTimes = {}
        self.lqTimes = {}
        self.joinflag = false
        self.ulevelflag = false
        self.alevelflag = false
        self.eventPool = {}
        self.reportr = false
        self.curLife = 3
        self.buff = nil
        self.eidx = nil
        self.prescore = 0
        self.curTab = 1
        self.init = true
    end
    -- self:initFalseData()
    if data ~= nil then
        if data.info.state then
            self.curState = data.info.state
        end
        if data.info.troops and data.info.troopsnum then
            self.curShip = {}
            for k,v in pairs(data.info.troops) do
                table.insert(self.curShip,{v,data.info.troopsnum[k]})
            end
        end
        if data.info.pool then
            self.curShipList=data.info.pool
        end
        if data.info.choosearea then
            self.curSea = string.sub(data.info.choosearea,3)
        end
        if data.info.areaList then
            self.curSeaLv = {}
            for i=1,7,1 do
                self.curSeaLv[i] = data.info.areaList["ar"..i]
            end
        end
        if data.info.winnum then
            self.curWin = data.info.winnum
        end
        if data.info.losenum then
            self.curLose = data.info.losenum
        end
        if data.info.bt then
            self.curBuyTimes = data.info.bt
        end
        if data.info.score then
            self.curScore = data.info.score
        end
        if data.info.dinfo then
            self.curEnemy = {}
            for k,v in pairs(data.info.dinfo) do
                if v.npc then
                    self.curEnemy[k] = self:getCfg("npcList")[v.npcid]
                    self.curEnemy[k].param = v.param
                    self.curEnemy[k].score = v.score
                    self.curEnemy[k].npcid = v.npcid
                    self.curEnemy[k].type = v.type
                else
                    self.curEnemy[k] = v
                end
            end
        end
        if data.info.egid then
            self.curEvents = data.info.egid
        end
        if data.props then
            self.p1 = data.props.p1 or 0
            self.p2 = data.props.p2 or 0
        end
        if data.info.task then
            self.task = data.info.task
        end
        if data.info.shop then
            self.shopList = data.info.shop
        end
        if data.info.sts then
            self.shopLastRefresh = data.info.sts
        end
        if data.info.zg then
            self.zgTimes = {}
            self.lqTimes = {}
            for i=1,SizeOfTable(data.info.zg),1 do
                local data1 = data.info.zg["gf"..i]
                self.zgTimes[i] = data1[1]
                self.lqTimes[i] = data1[2]
            end
        end
        if data.info.joinflag then
            self.joinflag = data.info.joinflag
        end
        if data.info.ulevelflag then
            self.ulevelflag = data.info.ulevelflag
        end
        if data.info.alevelflag then
            self.alevelflag = data.info.alevelflag
        end
        if data.info.st then
            self.st = data.info.st
        end
        if data.info.et then
            self.et = data.info.et
        end
        if data.ascore then
            self.myAllianceScore = data.ascore
        end
        if data.info.reportr then
            self.reportr = data.info.reportr
        end
        if data.info.loselimit then
            self.curLife = data.info.loselimit
        end
        if data.info.buff then
            self.buff = data.info.buff
        end
        self.eidx = nil
        if data.info.eidx then
            self.eidx = data.info.eidx
        end
        if data.info.prescore then
            self.prescore = data.info.prescore
        end
        local eventGroup = self:getCfg("eventGroupList")[self.curEvents]
        if eventGroup then
            local event = eventGroup.events[self.eidx]
            if event then
                if event == "e4" then
                    if data.info.e4pool then
                        self.eventPool=data.info.e4pool
                    end
                end
                if event == "e5" then
                    if data.info.e5pool then
                        self.eventPool=data.info.e5pool
                    end
                end
            end
        end
    end
    return true
end

function seaDrillWarVoApi:getCfg(key)
    if key == nil then
        return seaDrillWarCfg
    else
        return seaDrillWarCfg[key]
    end
end

function seaDrillWarVoApi:getData(key)
    return self[key]
end

function seaDrillWarVoApi:setData(key,value)
    self[key] = value
end

function seaDrillWarVoApi:switchOpen()
    if not base.seadrillwar or base.seadrillwar == 0 then
        return false
    end
    local isOpen=base.seadrillwar <= base.serverTime
    return isOpen
end

function seaDrillWarVoApi:isOpen()
    if not self.switchOpen() then
        return false
    end
    if self.st and self.et then
        return base.serverTime >= self.st and base.serverTime <= self.et
    end
    local week = self:getCfg("openWeek")
    local time = self:getCfg("openTime")
    local hour1,min1 = time[1][1],time[1][2]
    local hour2,min2 = time[2][1],time[2][2]
    local curWeek = G_getFormatWeekDay(base.serverTime)
    if curWeek ~= week then
        return false
    else
        local time0 = G_getWeeTs(base.serverTime)
        local time1 = time0 + hour1 * 3600 + min1 * 60
        local time2 = time0 + hour2 * 3600 + min2 * 60
        return time1 <= base.serverTime and time2 >= base.serverTime
    end
end

function seaDrillWarVoApi:canPlay(noTips)
    if self:switchOpen() == false then
        if not noTips then
            G_showTipsDialog(getlocal("not_open"))
        end
        return false
    end
    local myAlliance = allianceVoApi.selfAlliance
    if (not myAlliance) or self.joinflag then
        if not noTips then
            G_showTipsDialog(getlocal("seaDrillWar_joinflag"))
        end
        return false
    end
    local allianceLv = myAlliance and allianceVoApi.selfAlliance.level or 0
    if allianceLv < self:getCfg("allianceLvLimt") then
        if not noTips then
            G_showTipsDialog(getlocal("rebelReactor_acPrompt_1",{self:getCfg("allianceLvLimt")}))
        end
        return false
    end
    if self.alevelflag then
        if not noTips then
            G_showTipsDialog(getlocal("seaDrillWar_alevelflag",{self:getCfg("allianceLvLimt")}))
        end
        return false
    end
    local myLevel = playerVoApi:getPlayerLevel()
    if myLevel < self:getCfg("playerLvLimit") then
        if not noTips then
            G_showTipsDialog(getlocal("equip_explore_unlock",{self:getCfg("playerLvLimit")}))
        end
        return false
    end
    if self.ulevelflag then
        if not noTips then
            G_showTipsDialog(getlocal("seaDrillWar_ulevelflag",{self:getCfg("playerLvLimit")}))
        end
        return false
    end
    return true
end

function seaDrillWarVoApi:taskCanReward()
    if self:isOpen() == false then
        return false
    end
    local cfg = seaDrillWarVoApi:getCfg("taskList")
    if self.task then
        for k,v in pairs(self.task) do
            for k1,v1 in pairs(cfg) do
                if v1[k] then
                    local taskCfg = v1[k][v[1]]
                    local max = taskCfg.value
                    if v[2] >= max and v[3] <= 0 then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function seaDrillWarVoApi:nextOpenTime()
    if self.st and self.et then
        local week = self:getCfg("openWeek")
        local curWeek = G_getFormatWeekDay(base.serverTime)
        if curWeek < week then
            return self.st
        end
        if curWeek == week then
            if base.serverTime < self.st then
                return self.st
            else
                return self.st + 7*86400
            end
        end
        return self.st + 7*86400
    end
    local week = self:getCfg("openWeek")
    local time = self:getCfg("openTime")
    local hour1,min1 = time[1][1],time[1][2]
    local hour2,min2 = time[2][1],time[2][2]
    local curWeek = G_getFormatWeekDay(base.serverTime)
    if curWeek < week then
        return G_getWeeTs(base.serverTime) + 86400 * (week - curWeek) + hour1 * 3600 + min1 * 60
    elseif curWeek > week then
        return G_getWeeTs(base.serverTime) + 86400 * (week + 7 - curWeek) + hour1 * 3600 + min1 * 60 
    elseif curWeek == week then
        local time0 = G_getWeeTs(base.serverTime)
        local time1 = time0 + hour1 * 3600 + min1 * 60
        local time2 = time0 + hour2 * 3600 + min2 * 60
        if time1 > time0 then
            return G_getWeeTs(base.serverTime) + hour1 * 3600 + min1 * 60
        else
            return G_getWeeTs(base.serverTime) + 86400 * 7 + hour1 * 3600 + min1 * 60
        end
    end
end

function seaDrillWarVoApi:closeTime()
    if self.et then
        return self.et
    end
    local time = self:getCfg("openTime")
    local hour1,min1 = time[1][1],time[1][2]
    local hour2,min2 = time[2][1],time[2][2]
    local time0 = G_getWeeTs(base.serverTime)
    local time2 = time0 + hour2 * 3600 + min2 * 60
    return time2
end

function seaDrillWarVoApi:isMode2()
    return self.curWin >= self:getCfg("changeModeWin")
end

function seaDrillWarVoApi:getPower(shipList)
    local power = 0
    if shipList == nil then
        shipList = self.curShip
    end
    for k,v in pairs(shipList) do
        local tank = tankCfg[tonumber(RemoveFirstChar(v[1]))]
        power = power + tank.fighting * v[2] / 1000
    end
    return power
end

function seaDrillWarVoApi:getLife()
    return self.curLife or 0
    -- local maxLife = self:getCfg("loseNumsLimit")
    -- return maxLife-self:getData("curLose")+self:getData("curBuyTimes")
end

function seaDrillWarVoApi:haveTimes()
    if self.curState and self.curWin and self:getLife()~=nil then
        return self.curState >= 4 and self.curWin < self:getCfg("finishWinNums") and self:getLife() > 0
    end
    return false
end

function seaDrillWarVoApi:getRobotName(num1,num2,num3)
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

function seaDrillWarVoApi:zgCanReward()
    local zgTimes = self.zgTimes
    local lqTimes = self.lqTimes
    if zgTimes and lqTimes then
        for k,v in pairs(zgTimes) do
            if zgTimes[k] > lqTimes[k] then
                return true
            end
        end
    end
    return false
end

function seaDrillWarVoApi:initRank(data)
    self.personRank = data[1][2]
    self.allianceRank = data[2][2]
    self.myRank = data[1][1]
    self.myAllianceRank = data[2][1]
end

function seaDrillWarVoApi:getSeaCfg(idx,lv)
    local sea = tonumber(self:getData("curSea"))
    if idx then
        sea = idx
    end
    local seaLv = self:getData("curSeaLv")[sea]
    if lv then
        seaLv = lv
    end
    local seaCfg = self:getCfg("areaList")["ar"..sea][seaLv]
    return seaCfg
end

function seaDrillWarVoApi:getAttrStr(attr)
    if attr[1] == "first" then
        if attr[2] < 0 then
            return attr[2]
        else
            return "+"..attr[2]
        end
    else
        if attr[2] < 0 then
            return (attr[2]*100).."%"
        else
            return "+"..(attr[2]*100).."%"
        end
    end
end

function seaDrillWarVoApi:showMainDialog(layerNum,callBack)--军演第一猛团
    if not self:switchOpen() then
        G_showTipsDialog(getlocal("not_open"))
        do return end
    end
    local cb = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:onRefreshData(sData.data.seadrillwar)
            if self:canPlay() then
                local cb1 = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        self:onRefreshData(sData.data.seadrillwar)
                        self.personRank = sData.data.list[1][2]
                        self.allianceRank = sData.data.list[2][2]
                        self.myRank = sData.data.list[1][1]
                        self.myAllianceRank = sData.data.list[2][1]
                        require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarDialog")
                        local td = seaDrillWarDialog:new()
                        local tabTb = {getlocal("seaDrillWar_tab1"),getlocal("seaDrillWar_tab2"),getlocal("seaDrillWar_tab3"),getlocal("seaDrillWar_tab4")}
                        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("seaDrillWar_title"), true, layerNum)
                        sceneGame:addChild(dialog,layerNum)
                    end
                end
                socketHelper:seaDrillWar_rank(cb1)
            end
        end
    end
    socketHelper:seaDrillWar_get(cb)
end

function seaDrillWarVoApi:showSelectShip(layerNum,callBack)
    if #self.curShipList == 3 then
        require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarSelectShipDialog")
        local td = seaDrillWarSelectShipDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("seaDrillWar_selectShip"), true, layerNum)
        sceneGame:addChild(dialog,layerNum)
    else
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:onRefreshData(sData.data.seadrillwar)
                require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarSelectShipDialog")
                local td = seaDrillWarSelectShipDialog:new()
                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("seaDrillWar_selectShip"), true, layerNum)
                sceneGame:addChild(dialog,layerNum)
            end 
        end
        socketHelper:seaDrillWar_rand(cb)
    end
end

function seaDrillWarVoApi:showSelectSea(layerNum,callBack)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarSelectSeaDialog")
    local td = seaDrillWarSelectSeaDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("seaDrillWar_selectSea"), true, layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function seaDrillWarVoApi:showZg(layerNum,acDialog,flag)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarZgDialog")
    local td = seaDrillWarZgDialog:new(flag)
    local dialog = td:init(layerNum,CCSizeMake(480,450),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showPlayerTeam(layerNum,acDialog,name,sea,seaLv,team)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarOthersTeamDialog")
    local td = seaDrillWarOthersTeamDialog:new(name,sea,seaLv,team)
    local dialog = td:init(layerNum,CCSizeMake(560,360),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showSeaLvUp(layerNum,acDialog)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarSeaLvUPDialog")
    local td = seaDrillWarSeaLvUPDialog:new()
    local dialog = td:init(layerNum,CCSizeMake(540,400),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showMatch(layerNum,troops,troopsnum,callBack)
    if self.curEnemy == nil or #self.curEnemy > 0 then
        require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarMatchDialog")
        local td = seaDrillWarMatchDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("seaDrillWar_match"), true, layerNum)
        sceneGame:addChild(dialog,layerNum)
    else
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if sData.data.seadrillwar then
                self:onRefreshData(sData.data.seadrillwar)
                eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
            end
            if ret == true then
                require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarMatchDialog")
                local td = seaDrillWarMatchDialog:new()
                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("seaDrillWar_match"), true, layerNum)
                sceneGame:addChild(dialog,layerNum)
            end
        end
        socketHelper:seaDrillWar_match(cb,troops,troopsnum)
    end
end

function seaDrillWarVoApi:showBattle(layerNum,enemy,zk,ships,callBack)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarBattleDialog")
    local td = seaDrillWarBattleDialog:new(enemy,zk,ships)
    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, "", true, layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function seaDrillWarVoApi:showEvent(layerNum,acDialog,ships,score)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarEventDialog")
    local td = seaDrillWarEventDialog:new(ships)
    local dialog = td:init(layerNum,CCSizeMake(640,588),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showEv2(layerNum,acDialog,value,eidx)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarEv2Dialog")
    local td = seaDrillWarEv2Dialog:new(value,eidx)
    local dialog = td:init(layerNum,CCSizeMake(540,450),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showEv3(layerNum,acDialog,ships,eidx,curShip)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarEv3Dialog")
    local td = seaDrillWarEv3Dialog:new(ships,eidx,curShip)
    local dialog = td:init(layerNum,CCSizeMake(540,800),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showReport(layerNum,acDialog,data)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarReportDialog")
    local td = seaDrillWarReportDialog:new(data)
    local dialog = td:init(layerNum,CCSizeMake(540,700),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showEnd(layerNum,acDialog)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarEndDialog")
    local td = seaDrillWarEndDialog:new()
    local dialog = td:init(layerNum,CCSizeMake(640,512),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showReward(layerNum,acDialog,initTab)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarRewardDialog")
    local td = seaDrillWarRewardDialog:new(initTab)
    local dialog = td:init(layerNum,CCSizeMake(540,800),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showBuyLife(layerNum,acDialog,price,cb)
    local myGems = playerVoApi:getGems()
    if myGems >= price then
        require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarBuyLifeDialog")
        local td = seaDrillWarBuyLifeDialog:new(price,cb)
        local dialog = td:init(layerNum,CCSizeMake(540,400),acDialog)
        sceneGame:addChild(dialog,layerNum) 
    else
        G_checkGem(price,getlocal("seaDrillWar_buyLifeDesc",{price}),layerNum,cb,function ()end,nil)
    end
end

function seaDrillWarVoApi:showDFWin(layerNum,acDialog,score)
    require("luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarDFWinDialog")
    local td = seaDrillWarDFWinDialog:new(score)
    local dialog = td:init(layerNum,CCSizeMake(640,360),acDialog)
    sceneGame:addChild(dialog,layerNum) 
end

function seaDrillWarVoApi:showLvMax(layerNum,pos,areaId)
    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        self.touchDialogBg1:removeFromParentAndCleanup(true)
    end
    self.touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(130, 50, 1, 1),touchDialog);
    self.touchDialogBg1:setTouchPriority(-(layerNum-1)*20-2)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg1:setContentSize(rect1)
    self.touchDialogBg1:setOpacity(1)
    self.touchDialogBg1:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg1,layerNum);

    local bgLayer = G_addScale9Sp(self.touchDialogBg1,pos,"TankInforPanel.png",CCRect(20, 20, 10, 10),CCSizeMake(300,250),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(bgLayer,ccp(150,225),getlocal("seaDrillWar_lvMaxPreview"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addSp(bgLayer,ccp(150,200),"seaDrillWar_line.png",{anchorCcp=ccp(0.5,0.5)})

    local cfgList = self:getCfg("areaList")["ar"..areaId]
    local seaCfg = cfgList[#cfgList]

    local lv = seaCfg.lv
    G_addLb(bgLayer,ccp(150,180),"Lv."..lv,22,{anchorCcp=ccp(0.5,0.5)})

    for k,v in pairs(seaCfg.baseAttr) do
        G_addLb(bgLayer,ccp(125,180-45 * k),getlocal("purifying_common")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
        G_addSp(bgLayer,ccp(150,180-45 * k),"newAttIcon_"..v[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addLb(bgLayer,ccp(175,180-45 * k),seaDrillWarVoApi:getAttrStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end
    
    G_addLb(bgLayer,ccp(125,140-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_kezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(bgLayer,ccp(150,140-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr1[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    G_addLb(bgLayer,ccp(175,140-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr1),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(bgLayer,ccp(125,100-45 * #seaCfg.baseAttr),getlocal("seaDrillWar_beikezhi")..":",G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addSp(bgLayer,ccp(150,100-45 * #seaCfg.baseAttr),"newAttIcon_"..seaCfg.attr2[1]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    G_addLb(bgLayer,ccp(175,100-45 * #seaCfg.baseAttr),seaDrillWarVoApi:getAttrStr(seaCfg.attr2),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
end

function seaDrillWarVoApi:showAttrDetail(layerNum,pos)
    local function touchDialog()
        PlayEffect(audioCfg.mouseClick)
        self.touchDialogBg2:removeFromParentAndCleanup(true)
    end
    self.touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(130, 50, 1, 1),touchDialog);
    self.touchDialogBg2:setTouchPriority(-(layerNum-1)*20-2)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg2:setContentSize(rect1)
    self.touchDialogBg2:setOpacity(1)
    self.touchDialogBg2:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg2,layerNum);

    local bgLayer = G_addScale9Sp(self.touchDialogBg2,pos,"TankInforPanel.png",CCRect(20, 20, 10, 10),CCSizeMake(300,270),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(bgLayer,ccp(150,245),getlocal("seaDrillWar_attrPreview"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addSp(bgLayer,ccp(150,220),"seaDrillWar_line.png",{anchorCcp=ccp(0.5,0.5)})

    local posTb = {
        ccp(40,195),
        ccp(190,195),
        ccp(40,145),
        ccp(190,145),
        ccp(40,95),
        ccp(190,95),
        ccp(40,45),
    }
    local attrTb = {"dmg","maxhp","accuracy","evade","crit","anticrit","first"}
    for i=1,7,1 do
        G_addSp(bgLayer,posTb[i],"newAttIcon_"..attrTb[i]..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
        G_addLb(bgLayer,ccp(posTb[i].x+30,posTb[i].y),getlocal("superEquip_attUp_"..attrTb[i]),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end
end