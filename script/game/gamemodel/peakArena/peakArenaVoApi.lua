require "luascript/script/config/gameconfig/peakArenaCfg"
require "luascript/script/game/gamemodel/peakArena/peakArenaReportVoApi"
-- 巅峰竞技场
peakArenaVoApi=
{   
    gradeMap = {"S","A","B","C","D"}, -- 定义段位等级映射

    startTime = 0, -- 活动开始时间
    crossIp = nil, -- 跨服ip地址

    battleTimes = 0, -- 挑战次数
    winTimes = 0, -- 获胜次数
    leftTimes = 0, -- 剩余挑战次数
    buyTimes = 0, -- 今日已购买挑战次数
    myScore = 0, -- 我的积分
    buffList = {}, -- buff列表
    taskList = nil, -- 任务列表

    myDonate = 0, -- 我贡献的人气
    myVMedal = 0, -- 我的v章数量
    myServerPopularyRank = 0, -- 我服务器人气排名
    myServerPopulary = 0, -- 我服务器人气值

    myGrade = 0, -- 我的当前段位
    myRank = 0, -- 当前段位中排名
    opponentList = nil, -- 可挑战列表
    upgradeOppoList = nil, -- 晋级挑战列表

    shopBuyList = nil, -- 商店购买次数

    serverList = nil, -- 服务器列表

    rankList = {}, -- 3种排行榜 1=贡献名单 2=人气登顶 3=个人段位排行

    mirrorGrade = 0, -- 镜像段位
    mirrorRank = 0, -- 镜像排名
    mirrorPower = 0, -- 镜像战斗力

    seaInfo = {}, -- 海区信息
}

-- 清理数据
function peakArenaVoApi:clear()
    self.gradeMap = {"S","A","B","C","D"} -- 定义段位等级映射
    self.startTime = 0 -- 活动开始时间
    self.crossIp = nil -- 跨服ip地址

    self.battleTimes = 0 -- 挑战次数
    self.winTimes = 0 -- 获胜次数
    self.leftTimes = 0 -- 剩余挑战次数
    self.buyTimes = 0 -- 今日已购买挑战次数
    self.myScore = 0 -- 我的积分
    self.buffList = {} -- buff列表
    self.taskList = nil -- 任务列表

    self.myDonate = 0 -- 我贡献的人气
    self.myVMedal = 0 -- 我的v章数量
    self.myServerPopularyRank = 0 -- 我服务器人气排名
    self.myServerPopulary = 0 -- 我服务器人气值

    self.myGrade = 0 -- 我的当前段位
    self.myRank = 0 -- 当前段位中排名
    self.opponentList = nil -- 可挑战列表
    self.upgradeOppoList = nil -- 晋级挑战列表

    self.shopBuyList = nil -- 商店购买次数

    self.serverList = nil -- 服务器列表

    self.rankList = {} -- 3种排行榜 1=贡献名单 2=人气登顶 3=个人段位排行

    self.mirrorGrade = 0 -- 镜像段位
    self.mirrorRank = 0 -- 镜像排名
    self.mirrorPower = 0 -- 镜像战斗力

    self.seaInfo = {}
end

function peakArenaVoApi:initData(data)
    if data then
        if data.battles then
            self.battleTimes = data.battles
        end
        if data.win then
            self.winTimes = data.win
        end
        if data.buy then
            self.buyTimes = data.buy
        end
        if data.score then
            self.myScore = data.score
        end
        if data.times then
            self.leftTimes = data.times
        end
        if data.attribute then
            self.buffList = data.attribute
        end
        if data.task then
            self.taskList = data.task
        end
        if data.grade then
            self.myGrade = tonumber(data.grade) 
        end
        if data.rank then
            self.myRank = tonumber(data.rank)
        end
        if data.cl then
            self.opponentList = data.cl
        end
        if data.ul then
            self.upgradeOppoList = data.ul
        end
        if data.shop then
            self.shopBuyList = data.shop
        end
        if data.gemscontri then
            self.myDonate = data.gemscontri
        end
        if data.vmedal then
            self.myVMedal = data.vmedal
        end
        if data.sea then
            self.seaInfo = data.sea
        end
        if data.dtroop then
            local defTroop = data.dtroop
            if defTroop then
                if defTroop.fleetInfo then
                    for k,v in pairs(defTroop.fleetInfo) do
                        if v and v[1] and v[2] then
                            local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                            local num=tonumber(v[2])
                            tankVoApi:setTanksByType(G_troopType_peakArena1,k,tid,num)
                        else
                            tankVoApi:deleteTanksTbByType(G_troopType_peakArena1,k)
                        end
                    end
                end
                if defTroop.hero then
                    heroVoApi:setPeakArenaDefenseHeroList(defTroop.hero)
                end
                if defTroop.equip then
                    superEquipVoApi:setBattleEquip(G_troopType_peakArena1,defTroop.equip)
                end
                if defTroop.plane then
                    planeVoApi:setBattleEquip(G_troopType_peakArena1,defTroop.plane)
                end
                if defTroop.sequipSkill then
                    redEquipVoApi:setBattleEquipSkill(G_troopType_peakArena1,defTroop.sequipSkill)
                end
                if defTroop.aitroops then
                    AITroopsFleetVoApi:setAITroopsByType(G_troopType_peakArena1, defTroop.aitroops)
                end
                GF_setTroops(G_troopType_peakArena1, defTroop)
            end
        end
    end
end

-- 请求初始化数据
-- tType:1=挑战列表 or 2=晋级列表
-- cType:为2 则进行换一批操作
function peakArenaVoApi:requestInitData(callBack,tType,cType)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.peakarena.oldgrade,sData.data.peakarena.oldrank)
            end
        end
    end
    socketHelper:peakArenaInit(requestCallBack,tType,cType)
end

function peakArenaVoApi:requestCrossInfoData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.crossIp = sData.data.crossip
            self.mirrorGrade = sData.data.mgrade or 0
            self.mirrorRank = sData.data.mrank or 0
            self.mirrorPower = sData.data.mfc or 0
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:peakArenaCrossInfo(requestCallBack)
end

-- 请求对手的部队信息
function peakArenaVoApi:requestOpponentInfo(callBack,index,pType)
    if self:getOpponentTroopInfo(index,pType)~=nil then
        if callBack then
            callBack()
        end
    else
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:addOpponentTroopInfo(index,sData.data.t,pType)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:peakArenaOpponentInfo(requestCallBack,index,pType)
    end
end

-- 请求参赛服务器数据
function peakArenaVoApi:requestServerListData(callBack)
    if self:getServerList()==nil then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.serverList = sData.data.l
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:peakArenaServerList(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求排行榜
-- rType: 1=贡献名单 2=人气登顶 3=个人段位排行
function peakArenaVoApi:requestRankListData(callBack,rType)
    if rType==1 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.rankList[rType] = sData.data.rank
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:peakArenaRankList(requestCallBack,rType)
    else
        local function requestCallBack(data)
            self.rankList[rType] = data.rank
            if rType==2 then
                self:formatPopularyRankAtt()
            end
            if callBack then
                callBack()
            end
        end
        self:requestRankData(requestCallBack,rType)
    end
end

-- 获取排行榜
function peakArenaVoApi:requestRankData(callBack,rType)
    local httpUrl="http://"..peakArenaVoApi:getCrossServerIp().."/tank-server/public/index.php/peakArena/peakArena/"
    httpUrl = httpUrl..(rType==2 and "getServerRank" or "getLadderRank")
    local reqTb = {st=self:getStartTime()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data)
            end
        end
    end
end

-- 获取战报列表
function peakArenaVoApi:requestRecordListData(callBack)
    local httpUrl="http://"..peakArenaVoApi:getCrossServerIp().."/tank-server/public/index.php/peakArena/peakArena/getBattleLogList"
    local reqTb = {st=self:getStartTime(),uid=playerVoApi:getUid()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            peakArenaReportVoApi:clear()
            peakArenaReportVoApi:addReport(retData.data)
            if callBack then
                callBack()
            end
        end
    end
end

-- 获取战报详情
function peakArenaVoApi:requestRecordDetailData(callBack,rid,isOther)
    local httpUrl="http://"..peakArenaVoApi:getCrossServerIp().."/tank-server/public/index.php/peakArena/peakArena/getBattleLogDetail"
    local reqTb = {rid=rid,uid=playerVoApi:getUid()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if retData.data and retData.data.report then
                if isOther==true then
                    if callBack then
                        callBack(retData.data.report)
                    end
                    do return end
                else
                    peakArenaReportVoApi:addReportHeroAccesoryAndLostship(rid,retData.data.report)
                end
            end
        end
    end
    if callBack then
        callBack()
    end
end

function peakArenaVoApi:showHelloDialog(layerNum)
    if playerVoApi:getPlayerLevel()<peakArenaCfg.main.unlocklevel then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{peakArenaCfg.main.unlocklevel}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaHelloDialog"
        local td=peakArenaHelloDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestCrossInfoData(showDialog)
end

-- 段位排名变化，显示动画
function peakArenaVoApi:showGradeChangeHandler(layerNum,oldGrade,oldRank,cType)
    if cType==1 and (oldGrade<self:getMyGrade() or (oldGrade==self:getMyGrade() and oldRank<self:getMyRank())) then
        self:showGradeChangeSmallDialog(layerNum,nil,function()end,oldGrade,oldRank,self:getMyGrade(),self:getMyRank())
    elseif cType==2 and (oldGrade>self:getMyGrade() or (oldGrade==self:getMyGrade() and oldRank>self:getMyRank())) then
        self:showGradeChangeSmallDialog(layerNum,nil,function()end,oldGrade,oldRank,self:getMyGrade(),self:getMyRank())
    end
end

function peakArenaVoApi:showArenaDialog(layerNum)
    if self:checkPeakStatus2(0)==false then
        do return end
    end
    if self:checkPeakStatus1(1)==false then
        do return end
    end
    local function callBack(oldGrade,oldRank)
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaDialog"
        local td=peakArenaDialog:new()
        local tab = {getlocal("peakArena_arenaTab1"),getlocal("peakArena_arenaTab2"),getlocal("peakArena_arenaTab3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tab,nil,nil,getlocal("peakArena_arenaBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)

        self:showGradeChangeHandler(layerNum+2,oldGrade,oldRank,1)
    end
    if planeVoApi:needInitData()==true then
        local function requestPlaneData()
            self:requestInitData(callBack,1,1)
        end
        planeVoApi:planeGet(requestPlaneData)
    else
        self:requestInitData(callBack,1,1)
    end
end

-- 巅峰竞技场 设置挑战阵型
function peakArenaVoApi:showSetTroopDialog(layerNum,index,pType)
    if pType~=3 and self:checkPeakStatus1(1)==false then
        do return end
    end
    if pType~=3 and self:checkPeakStatus2(3)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaSetTroopDialog"
        local td=peakArenaSetTroopDialog:new(index,pType)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetCard"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 巅峰竞技场 介绍（规则和参赛服务器）
function peakArenaVoApi:showIntroduceDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaIntroduceDialog"
        local td=peakArenaIntroduceDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_introduce"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 每日任务和每日积分
function peakArenaVoApi:showDailyTaskSmallDialog(layerNum,parent,closeCallBack)
    require "luascript/script/game/scene/gamedialog/peakArena/peakArenaDailyTaskSD"
    local td=peakArenaDailyTaskSD:new()
    td:init(layerNum,parent,closeCallBack)
end

-- 对手部队详情
function peakArenaVoApi:showTroopDetailSmallDialog(layerNum,parent,troop,idx)
    troop.peakArenaIdx = idx
    greatRouteVoApi:showTroopInfoSD(layerNum,parent,troop)
end

-- 晋级对手列表
function peakArenaVoApi:showUpgradeSmallDialog(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaUpgradeSD"
        local td=peakArenaUpgradeSD:new()
        td:init(layerNum,parent)
    end
    self:requestInitData(showDialog,2,1)
end

-- 段位或排名变化
function peakArenaVoApi:showGradeChangeSmallDialog(layerNum,parent,callBack,oldGrade,oldRank,newGrade,newRank)
    if self:checkPeakStatus1(1,true)==false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/peakArena/peakArenaGradeChangeSD"
    local td=peakArenaGradeChangeSD:new()
    td:init(layerNum,parent,callBack,oldGrade,oldRank,newGrade,newRank)
end

-- 段位晋级介绍
function peakArenaVoApi:showGradeInfoSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/peakArena/peakArenaGradeInfoSD"
    local td=peakArenaGradeInfoSD:new()
    td:init(layerNum,parent,callBack)
end

-- 巅峰竞技场 竞技记录
function peakArenaVoApi:showRecordDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaRecordDialog"
        local td=peakArenaRecordDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_record"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    peakArenaVoApi:requestRecordListData(showDialog)
end

-- 巅峰竞技场 排行榜
function peakArenaVoApi:showRankDialog(layerNum)
    if self:checkPeakStatus2(0)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaRankDialog"
        local td=peakArenaRankDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_rank"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestRankListData(showDialog,3)
end

-- 巅峰竞技场 人气登顶
function peakArenaVoApi:showPopularyDialog(layerNum)
    if self:checkPeakStatus2(0)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaPopularyDialog"
        local td=peakArenaPopularyDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_popularBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestRankListData(showDialog,2)
end

-- 人气登顶 贡献名单
function peakArenaVoApi:showDonateListSmallDialog(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaDonateListSD"
        local td=peakArenaDonateListSD:new()
        td:init(layerNum,parent,callBack)
    end
    self:requestRankListData(showDialog,1)
end

-- 巅峰竞技场 商店
function peakArenaVoApi:showShopDialog(layerNum)
    if self:checkPeakStatus2(0)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/peakArena/peakArenaShopDialog"
        local td = peakArenaShopDialog:new()
        local tabTb = {getlocal("serverwar_shop"),getlocal("peakArena_shopTab2")}
        local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("market"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:peakArenaShopGet(requestCallBack)
end

function peakArenaVoApi:getOpenLevel()
    return peakArenaCfg.main.unlocklevel
end

function peakArenaVoApi:setStartTime(time)
    self.startTime = time
end

function peakArenaVoApi:getStartTime()
    return self.startTime
end

function peakArenaVoApi:getOpenTime()
    return self:getStartTime(),self:getStartTime() + (peakArenaCfg.main.prepareDay + peakArenaCfg.main.battleDay + peakArenaCfg.main.giftDay)*86400
end

function peakArenaVoApi:isOpen()
    local st,et = self:getOpenTime()
    if st and et and base.serverTime>=st and base.serverTime<=et then
        return true
    else
        return false
    end
end

-- 多人活动页签内巅峰竞技场的红点
function peakArenaVoApi:getRedPointNum()
    return 0
end

-- 多人活动页签内是否转圈
function peakArenaVoApi:checkFlicker()
    if peakArenaVoApi:getStatusAndLeftTime()==1 then
        return true
    else
        return false
    end
end

-- 获取竞争对手列表
function peakArenaVoApi:getOpponentList()
    return self.opponentList
end

-- 获取晋级对手列表
function peakArenaVoApi:getUpgradeOpponentList()
    return self.upgradeOppoList
end

-- 获取我的段位
function peakArenaVoApi:getMyGrade()
    return self.myGrade
end

-- 获取我的段位排名
function peakArenaVoApi:getMyRank()
    return self.myRank
end

-- 获取我的参战场次
function peakArenaVoApi:getMyBattleTimes()
    return self.battleTimes
end

-- 获取我的获胜场次
function peakArenaVoApi:getMyWinTimes()
    return self.winTimes
end

-- 获取当前赛期状态
function peakArenaVoApi:getStatusAndLeftTime()
    local st = self:getStartTime()
    local time1 = st + peakArenaCfg.main.prepareDay*86400
    local time2 = time1 + peakArenaCfg.main.battleDay*86400
    local time3 = time2 + peakArenaCfg.main.giftDay*86400
    local status = 100
    local leftTime = 0
    if base.serverTime>st then
        if base.serverTime<time1  then
            status = 0
            leftTime = time1 - base.serverTime
        elseif base.serverTime<time2 then
            status = 1
            leftTime = time2 - base.serverTime
            local zeroTime = G_getWeeTs(base.serverTime)
            local dataSt = zeroTime+peakArenaCfg.main.settlementTime[1]*3600+peakArenaCfg.main.settlementTime[2]*60
            local dataEt = zeroTime+86400
            if base.serverTime>=dataSt then
                status = 3
                leftTime = dataEt - base.serverTime
            end
        elseif base.serverTime<time3 then
            status = 2
            leftTime = time3 - base.serverTime
        end
    else
        leftTime = st - base.serverTime
    end
    return status,leftTime,getlocal("peakArena_status_"..status)
end

-- noLvFont:不要“级”字
function peakArenaVoApi:getGradeStr(grade,noLvFont)
    local str = self.gradeMap[grade]
    if noLvFont==true then
        return str
    else
        return getlocal("ac_ryml_lb2",{str})
    end
end

-- 获取段位排名的文字
function peakArenaVoApi:getGradeAndRank(grade,rank)
    local rankStr = rank
    if grade==0 or rankStr==0 then
        return getlocal("dimensionalWar_out_of_rank")
    end
    return getlocal("peakArena_gradeRank",{self:getGradeStr(grade),rank})
end

-- 获取剩余的挑战次数
function peakArenaVoApi:getLeftTimes()
    local st=self:getStartTime()
    local otherAddNum = warTechVoApi:getAddNumByDes(22, st)
    return self.leftTimes,peakArenaCfg.main.freeChance+otherAddNum
end

-- 比较段位 自己和竞争对手的
-- true: 比自己段位排名高
function peakArenaVoApi:checkOpponentGradeWithMe(grade,rank)
    if self:getMyGrade()==0 or self:getMyRank()==0 then
        do return true end
    end
    if tonumber(grade)>self:getMyGrade() then
        return false
    elseif tonumber(grade)<self:getMyGrade() then
        return true
    else
        if tonumber(rank)>self:getMyRank() then
            return false
        else
            return true
        end
    end
    return true
end

function peakArenaVoApi:getBuffCfg(buffKey)
    local cfg
    for k,v in pairs(peakArenaCfg.buyAtt) do
        if v.key==buffKey then
            return v
        end
    end
end

function peakArenaVoApi:getBuffLevel(buffKey)
    local id = tonumber(RemoveFirstChar(buffKey))
    return self.buffList[id] or 0
end

-- 获取buff提升概率数值
function peakArenaVoApi:getUpgradePercent(fleetId,buffKey)
    local cfg = tankCfg[fleetId]
    local map = { ["5"]=1,["5.5"]=2,["6"]=3,["6.5"]=4,["7"]=5,["7.5"]=6,["8"]=7, }
    local shipIdx = map[tostring(cfg.level)]
    local buffCfg = self:getBuffCfg(buffKey) 
    local per = buffCfg.addRate[shipIdx] + buffCfg.rateUp[self:getBuffLevel(buffKey)+1]
    per = per > 1 and 1 or per
    return per
end

-- 获取buff提升概率字符串
function peakArenaVoApi:getUpgradePercentStr(fleetId,buffKey)
    local per = 0
    if fleetId then
        per = self:getUpgradePercent(fleetId,buffKey)
    end
    if per>0 then
        per = (per*100).."%%"
    end
    return per
end

-- 获取挑战时海区id
function peakArenaVoApi:getAttackSeaType()
    return self.seaInfo.a
end

-- 添加海区（地形）效果加成
function peakArenaVoApi:addSeaEffectInfo(parent,posX,posY,seaTypeId,descStr)

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,100))
    contentBg:setAnchorPoint(ccp(0,0.5))
    contentBg:setPosition(posX,posY)
    contentBg:setOpacity(0)
    parent:addChild(contentBg,1)

    local seaTypeIcon = CCSprite:createWithSpriteFrameName("world_ground_"..seaTypeId..".png")
    seaTypeIcon:setAnchorPoint(ccp(0,0.5))
    seaTypeIcon:setPosition(0,contentBg:getContentSize().height/2)
    seaTypeIcon:setScale(1.3)
    contentBg:addChild(seaTypeIcon)

    local seaTypeCfg = worldGroundCfg[seaTypeId]
    local seaTypeNameLb = GetTTFLabelWrap(getlocal(seaTypeCfg.name),G_getLS(22,18),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    seaTypeNameLb:setAnchorPoint(ccp(0,0))
    seaTypeNameLb:setPosition(seaTypeIcon:getPositionX()+seaTypeIcon:getContentSize().width*seaTypeIcon:getScale()+20,seaTypeIcon:getPositionY()+10)
    seaTypeNameLb:setColor(G_subTitleColor)
    contentBg:addChild(seaTypeNameLb)

    local posX = seaTypeNameLb:getPositionX()
    for k,v in pairs(seaTypeCfg.attType) do

        local buffNameLb=GetTTFLabelWrap(getlocal("world_ground_effect_"..v),G_getLS(22,18),CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        buffNameLb:setAnchorPoint(ccp(0,1))
        buffNameLb:setPosition(posX,seaTypeIcon:getPositionY()-10)
        contentBg:addChild(buffNameLb)

        local buffValue=seaTypeCfg.attValue[k].."%"
        if(seaTypeCfg.attValue[k]>=0)then
            buffValue="+"..buffValue
        end
        local buffValueLb=GetTTFLabel(buffValue,G_getLS(22,18))
        if(seaTypeCfg.attValue[k]>0)then
            buffValueLb:setColor(G_ColorEquipGreen)
        elseif(seaTypeCfg.attValue[k]<0)then
            buffValueLb:setColor(G_ColorRedFlower)
        end
        buffValueLb:setAnchorPoint(ccp(0,0.5))
        buffValueLb:setPosition(buffNameLb:getPositionX()+buffNameLb:getContentSize().width,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
        contentBg:addChild(buffValueLb)

        posX = posX + 230
    end

    if descStr then
        local descLb=GetTTFLabelWrap(descStr,G_t15,CCSizeMake(contentBg:getContentSize().width-seaTypeIcon:getPositionX()*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(seaTypeIcon:getPositionX()+7,G_is5x(-40,-10))
        contentBg:addChild(descLb)
    end

end

function peakArenaVoApi:getRewardTb(score,medal)
    local retTb = {}
    retTb.peakarena = {}
    if score and score>0 then
        local cell = { score=score or 0, index=1 }
        table.insert(retTb.peakarena,cell)
    end
    if medal and medal>0 then
        local cell = { vMedal=medal or 0, index=2 }
        table.insert(retTb.peakarena,cell)
    end
    return retTb
end

function peakArenaVoApi:addOpponentTroopInfo(index,info,pType)
    if pType==2 then
        if self.upgradeOppoList and self.upgradeOppoList[index] then
            self.upgradeOppoList[index].detail = info
        end
    else
        if self.opponentList and self.opponentList[index] then
            self.opponentList[index].detail = info
        end
    end
end

function peakArenaVoApi:getOpponentTroopInfo(index,pType)
    if pType==2 then
        if self.upgradeOppoList and self.upgradeOppoList[index] then
            return self.upgradeOppoList[index].detail
        end
    else
        if self.opponentList and self.opponentList[index] then
            return self.opponentList[index].detail
        end
    end
end

function peakArenaVoApi:getServerList()
    return self.serverList
end

-- 帮助文字
function peakArenaVoApi:getHelpContentList(showType)
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "peakArena_help"
    -- if showType==2 then
    --     headStr = "oceanExpedition_battle"
    -- end
    for titleIndex=1,temNum do
        local title=getlocal(headStr.."_title_"..titleIndex)
        if string.find(title,headStr)==nil then
            local tb = {}
            tb.title=title
            for subtitleIndex=1,temNum do
                local function addContent()
                    local subtitle = getlocal(headStr.."_subtitle_"..titleIndex.."_"..subtitleIndex)
                    if string.find(subtitle,headStr)==nil then
                        tb["subtitle"..subtitleIndex]=subtitle
                        for contentIndex=1,temNum do
                            local param = {}
                            if titleIndex==2 and subtitleIndex==2 and contentIndex==1 then
                                param = {peakArenaCfg.main.settlementTime[1],peakArenaCfg.main.settlementTime[2],"0","00"}
                            elseif titleIndex==2 and subtitleIndex==2 and contentIndex==2 then
                                local leftTimes, freeNum = peakArenaVoApi:getLeftTimes()
                                param = {freeNum}
                            elseif titleIndex==2 and subtitleIndex==4 and contentIndex==2 then
                                param = {0}
                            elseif titleIndex==2 and subtitleIndex==6 and contentIndex==1 then
                                param = {peakArenaCfg.main.attLimit}
                            end
                            local content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex,param)
                            if string.find(content,headStr)==nil then
                                tb["content"..subtitleIndex.."_"..contentIndex]=content
                            end
                        end
                    end
                end
                addContent()
            end
            table.insert(list,tb)
        end
    end
    return list,colorList
end

-- 获取任务进度
function peakArenaVoApi:getTaskSchedule(idx)
    local num = 0
    if self.taskList and self.taskList[idx] then
        num = self.taskList[idx][1] or 0
    end
    return num
end

-- 获取任务领奖次数
function peakArenaVoApi:getTaskRewardTimes(idx)
    local num = 0
    if self.taskList and self.taskList[idx] then
        num = self.taskList[idx][2] or 0
    end
    return num
end

function peakArenaVoApi:buyChallengeTimes(layerNum,callBack)
    local costGems = peakArenaCfg.main.buyPrice[self.buyTimes+1] or peakArenaCfg.main.buyPrice[#peakArenaCfg.main.buyPrice]
    if costGems>playerVoApi:getGems() then
        GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),layerNum+1,costGems)
        do return end
    else
        local function confirm()
            local function buyCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    if callBack then
                        callBack()
                    end
                end
            end
            socketHelper:peakArenaBuyChallengeTimes(buyCallBack,costGems)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("peakArena_buyTimes",{costGems,peakArenaCfg.main.buyNum}),nil,layerNum)
    end
end

function peakArenaVoApi:getGradePic(grade)
    return "peakArena_grade"..grade..".png"
end

function peakArenaVoApi:checkMyGradeMax()
    if self:getMyGrade()==1 then
        return true
    else
        return false
    end
end

-- 获取竞技记录
function peakArenaVoApi:getReportData()
    return self.recordList
end

-- 获取段位排名变化文字
function peakArenaVoApi:getGradeChangeStr(grade,rank)
    local str = nil
    local flag = 2
    if grade~=0 then
        local str1 = nil
        if grade>0 then
            str1 = getlocal("peakArena_up")
            flag = 1
        else
            str1 = getlocal("peakArena_down")
        end
        str = getlocal("peakArena_gradeChange1",{str1,self:getGradeStr(math.abs(grade))})
    elseif rank~=0 then
        local str1 = nil
        if rank>0 then
            str1 = getlocal("peakArena_up")
            flag = 1
        else
            str1 = getlocal("peakArena_down")
        end
        str = getlocal("peakArena_gradeChange2",{str1,math.abs(rank)})
    else
        str = getlocal("peakArena_gradeChange3")
        flag = 0
    end
    return str,flag
end

function peakArenaVoApi:getRecordChallengeDesc(data)
    if tonumber(data.rtype)==1 then
        return getlocal("arena_rank_challenge",{self:getChallengerName(data.enemyName)})
    else
        return getlocal("arena_rank_defense",{self:getChallengerName(data.enemyName)})
    end
end

-- 排行榜列表
function peakArenaVoApi:getGradeRankList(idx)
    local list = self:getRankList(3)
    return list[idx] or {}
end

-- 人气登顶列表
function peakArenaVoApi:formatPopularyRankAtt()
    if self.rankList[2] then
        local rankList = {}
        for k,v in pairs(self.rankList[2]) do
            local att = {}
            for kk,vv in pairs(peakArenaCfg.main.att) do
                att[vv] = peakArenaCfg.main.attUp[kk]*(peakArenaCfg.main.attLimit-k+1)
            end
            v.sid = v.zid
            v.populary = v.score
            v.att = att
            table.insert(rankList,v)
            if tostring(v.zid)==tostring(base.curZoneID) then
                self.myServerPopularyRank = k
                self.myServerPopulary = v.populary
            end
        end
        self.rankList[2] = rankList 
    end
end

-- 人气登顶列表
function peakArenaVoApi:getPopularyList()
    return self:getRankList(2)
end

-- 获取贡献名单
function peakArenaVoApi:getPopularyDonateList()
    return self:getRankList(1)
end

function peakArenaVoApi:getMyScore()
    return self.myScore
end

function peakArenaVoApi:getShopBuyTimes(tabIdx,propKey)
    local times = 0
    if self.shopBuyList and self.shopBuyList[tabIdx] and self.shopBuyList[tabIdx][propKey] then
        times = self.shopBuyList[tabIdx][propKey]
    end
    return times
end

function peakArenaVoApi:getBuffAttUp(buffKey)
    local cfg = self:getBuffCfg(buffKey)
    local attUp = G_clone(cfg.att)
    local buffLv = self:getBuffLevel(buffKey)
    if buffLv<=0 then
        for k,v in pairs(attUp) do
            attUp[k] = 0
        end
    else
        for k,v in pairs(attUp) do
            attUp[k] = v*buffLv
        end
    end
    return attUp
end

-- 获取排行榜
-- 3种排行榜 1=贡献名单(服内) 2=人气登顶 3=个人段位排行
function peakArenaVoApi:getRankList(rType)
    return self.rankList[rType] or {}
end

-- 获取http服务器地址
function peakArenaVoApi:getCrossServerIp()
    -- if G_curPlatName()=="0" then -- 本地
    --     return "192.168.8.205"
    -- else
        return self.crossIp
    -- end
end

function peakArenaVoApi:getMyDonate()
    return self.myDonate
end

function peakArenaVoApi:getMyVMedal()
    return self.myVMedal
end

function peakArenaVoApi:getMyServerPopularyRank()
    return self.myServerPopularyRank
end

function peakArenaVoApi:getMyServerPopulary()
    return self.myServerPopulary
end

-- 解析昵称，是否有机器人
function peakArenaVoApi:getChallengerName(name)
    local str = string.sub(name,1,8)
    if str=="paRobot_" then
        local nameId = tonumber(string.sub(name,9))
        local bai = math.floor(nameId/100) + 1
        local shi = math.floor((nameId%100)/10) + 1
        local ge = nameId%10 + 1
        return getlocal("alienWeapon_npc_name_1_"..bai)..getlocal("alienWeapon_npc_name_2_"..shi)..getlocal("alienWeapon_npc_name_3_"..ge)
    else
        return name
    end
end

-- 获取当前段位的晋级需求（排名多少）
function peakArenaVoApi:getGradeUpgradeNeed(grade)
    return peakArenaCfg.main.upgradeNeed[grade] or peakArenaCfg.main.upgradeNeed[5]
end

function peakArenaVoApi:getMirrorGrade()
    return self.mirrorGrade
end

function peakArenaVoApi:getMirrorRank()
    return self.mirrorRank
end

function peakArenaVoApi:getMirrorPower()
    return self.mirrorPower
end

function peakArenaVoApi:showReportDetailDialog(layerNum,report,chatReport)
    require "luascript/script/game/scene/gamedialog/peakArena/peakArenaReportDetailDialog"
    local td=peakArenaReportDetailDialog:new(layerNum,report,chatReport,G_troopType_peakArena2)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function peakArenaVoApi:showReportDetailHandler(callBack,layerNum,reportIdx)
    local function showDetailHandler(report)
        self:showReportDetailDialog(layerNum,report)
    end
    local reportData = peakArenaReportVoApi:getReportList()[reportIdx]
    if reportData then
        if reportData.initReport==false then
            local function requestCallBack()
                local report = peakArenaReportVoApi:getReportList()[reportIdx]
                showDetailHandler(report)
                if callBack then
                    callBack()
                end
            end
            self:requestRecordDetailData(requestCallBack,reportData.rid)
        else
            showDetailHandler(reportData)
        end
    end
end

function peakArenaVoApi:showOtherReportDetail(layerNum,rid)
    local function showDialog()
        local function requestCallBack(report)
            local reportNew = peakArenaReportVoApi:addReportHeroAccesoryAndLostship(rid,report,true)
            self:showReportDetailDialog(layerNum,reportNew,true)
        end
        self:requestRecordDetailData(requestCallBack,rid,true)
    end
    if self:getCrossServerIp()==nil then
        self:requestCrossInfoData(showDialog)
    else
        showDialog()
    end
end

-- 任务是否有可领取的奖励
function peakArenaVoApi:checkCanOneKeyReward()
    local canRewardNum = 0
    if self.taskList then
        for k,v in pairs(self.taskList) do
            local cfg = peakArenaCfg.taskList[k]
            if v[1] and v[2] and v[1]>=cfg.num and v[2]<=0 then
                canRewardNum = canRewardNum + 1
            end
        end
    end
    return canRewardNum
end

-- 检查是否为挑战和结算期
function peakArenaVoApi:checkPeakStatus1(status,noTips)
    if self:getStatusAndLeftTime()~=status then
        local str = getlocal("peakArena_statusPrompt1",{getlocal("peakArena_status_"..status)})
        if noTips~=true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
        end
        return false
    end
    do return true  end
end

-- 检查是否为准备和数据维护期
function peakArenaVoApi:checkPeakStatus2(status,noTips)
    if self:getStatusAndLeftTime()==status then
        local str = getlocal("peakArena_statusPrompt2",{getlocal("peakArena_status_"..status)})
        if noTips~=true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
        end
        return false
    end
    do return true  end
end

-- 判断是否可以挑战
function peakArenaVoApi:checkCanBattle()
        
    -- 检查是否为挑战期
    local statusFlag = self:checkPeakStatus1(1)
    if statusFlag==false then
        return statusFlag
    end

    -- 检车是否设置防守部队
    local defenseTroop = tankVoApi:getTanksTbByType(G_troopType_peakArena1)
    local nullNum = 0
    for k,v in pairs(defenseTroop) do
        if SizeOfTable(v)==0 then
            nullNum = nullNum + 1
        end
    end
    if nullNum==6 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_battlePrompt1"),28)
        return false
    end

    -- 检查剩余挑战次数
    if peakArenaVoApi:getLeftTimes()<=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_battlePrompt2"),28)
        return false
    end

    do return true end
end

function peakArenaVoApi:getShopPropList(tabIdx)
    
    local shopTb = tabIdx==1 and peakArenaCfg.scoreShop or peakArenaCfg.finalShop
    local myGrade = self:getMyGrade()

    local function sortFunc1(a,b)
        if a and b and a.key and b.key then
            return tonumber(RemoveFirstChar(a.key))<tonumber(RemoveFirstChar(b.key))
        end
    end

    local list = {}
    if tabIdx==2 and myGrade>0 then
        local tmp = {}
        for k,v in pairs(shopTb) do
            v.key = k
            if v.groupNeed>=myGrade then
                table.insert(list,v) -- 当前段位可以购买的
            else
                table.insert(tmp,v) -- 当前段位不可以购买的
            end
        end
        table.sort(list,sortFunc1)
        table.sort(tmp,sortFunc1)
        for k,v in pairs(tmp) do
            table.insert(list,v)
        end
    else
        for k,v in pairs(shopTb) do
            v.key = k
            table.insert(list,v)
        end
        table.sort(list,sortFunc1)
    end

    return list
end

function peakArenaVoApi:getCanUseFleetNum(id)
    local tmp1,tmp2 = tacticalVoApi:getCanSelectShips()
    local hasFleetNum = 0
    if tmp2 and tmp2[id] then
        hasFleetNum = tmp2[id][1]
    end
    return hasFleetNum
end
