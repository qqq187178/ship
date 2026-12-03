require "luascript/script/config/gameconfig/narrowBattleCfg"

-- 狭路相逢 （跨服军团战）
narrowBattleVoApi=
{   
    initTime = nil, -- 是否初始化
    troopInfo = nil, -- 部队数据
    takeBackFlag = nil, -- 是有可以领取战舰(设置部队之后，报名失败或者退出军团)
    takeBackFleets = nil, -- 退回的船的数量详情
    applyinfo = nil, -- 报名信息
    curLineId = nil, -- 当前所在线路
    groupInfo = nil, -- 对战数据
    memberList = nil, -- 军团成员数据
    otherTroopData = nil, -- 他人部队数据
    crossHost = nil, -- 请求战报的ip
    battleDataList = nil, -- 战斗动画播放数据,用战报id当做key
    reportList = nil, -- 战报列表数据（按轮次和场次）每一条战报有id
    playDataList = nil, -- 战报数据整理，跟reportList的索引是一样的
    battleLogList = nil, -- 战况回放的补充数据，reportList的数据不够
    logPlayDataList = nil, -- battleLogList数据格式化之后
    replayPersonNumList = nil, -- 战斗回放人数列表
    userInfo = nil, -- 个人数据，击杀or商店购买
    coinNum = nil, -- 代币数量
    rankList = nil, -- 跨服排行榜
    lastInviteTime = nil, -- 上次邀请时间
    starData = nil, -- 军团当前星星总数（最新数据）
}

-- 清理数据
function narrowBattleVoApi:clear()
    self.initTime = nil
    self.troopInfo = nil
    self.takeBackFlag = nil
    self.takeBackFleets = nil
    self.applyinfo = nil
    self.curLineId = nil
    self.groupInfo = nil
    self.memberList = nil
    self.otherTroopData = nil
    self.reportList = nil
    self.playDataList = nil
    self.battleLogList = nil
    self.logPlayDataList = nil
    self.crossHost = nil
    self.battleDataList = nil
    self.replayPersonNumList = nil
    self.userInfo = nil
    self.coinNum = nil
    self.rankList = nil
    self.lastInviteTime = nil
    self.starData = nil
end

function narrowBattleVoApi:initData(data)

    if data then

        if data.incrTank ~= nil then -- 是否有可以领取的战舰
            self.takeBackFlag = data.incrTank
        end

        if data.applyinfo then -- 报名信息 线路数据
            self.applyinfo = data.applyinfo
        end

        if data.ncrossinfo then
            if data.ncrossinfo.tinfo then
                self.troopInfo = data.ncrossinfo.tinfo
                self:initTroops()
            end

            if data.ncrossinfo.line then
                self.curLineId = data.ncrossinfo.line
            end

            if data.ncrossinfo.info then
                self.userInfo = data.ncrossinfo.info
            end

            if data.ncrossinfo.cost then
                self.coinNum = data.ncrossinfo.cost
            end
            
            if data.ncrossinfo.tank then
                self.takeBackFleets = data.ncrossinfo.tank
            end

            if data.ncrossinfo.cStar then
                self.starData = data.ncrossinfo.cStar
            end
        end

        if data.group then
            self.groupInfo = data.group
        end

        if data.host then
            self.crossHost = data.host
        end
    end
end

-- 请求 初始化数据
function narrowBattleVoApi:requestInitData(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.initTime = base.serverTime
            if callBack then
                callBack()
            end
        end
    end
    if flag == true or self:checkNeedRefresh() == true then
        socketHelper:narrowBattleInit(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求 设置部队
function narrowBattleVoApi:requestSetTroops(callBack,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("save_success"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:narrowBattleSetTroops(requestCallBack,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
end

-- 请求 设置线路
-- flag: true 管理员操作换线路
function narrowBattleVoApi:requestSetLine(callBack,line,uid,flag)
    if self:getStatus() == 1 or self:getBattleSubStatus() == 1 then
    else
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt9"))
        do return end
    end
    local tmpUid = tonumber(uid)
    if tmpUid == playerVoApi:getUid() then
        tmpUid = nil
    end
    if flag == nil and self:getLineMemerNum(line) >= self:getCfg("branchMembers") then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt3"))
        do return end
    end
    local oldTb  = nil
    if flag then -- 管理员操作换线路
        oldTb = self:getTeamMemberList(line) -- 换线之前记录旧的替补们
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if callBack then
                callBack()
            end
            if oldTb ~= nil then
                local newTb = self:getTeamMemberList(line) -- 换线之后获取新的替补们
                for k, v in pairs(newTb[2]) do -- 找出新的替补
                    local findFlag = false
                    for kk, vv in pairs(oldTb[2]) do
                        if G_checkIsSameNumber(v.uid, vv.uid) == true then
                            findFlag = true
                        end
                    end
                    if findFlag == false then -- 没找到，说明是新来的替补，发私聊告诉他
                        self:sendChatToBeyondPartner(v.uid,v.name)
                        do break end
                    end
                end
            end
        end
    end
    socketHelper:narrowBattleSetLine(requestCallBack,line,tmpUid)
end

-- 请求 商店购买
function narrowBattleVoApi:requestShopBuy(callBack,sid,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:narrowBattleShopBuy(requestCallBack,sid,num)
end

-- 请求 部队操作日志
function narrowBattleVoApi:requestOperateLog(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.log)
            end
        end
    end
    socketHelper:narrowBattleOperateLog(requestCallBack)
end

-- 请求 获取部署信息数据
function narrowBattleVoApi:requestOperateGetTeamInfo(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                if sData.data and sData.data.memberList then
                    self.memberList = sData.data.memberList
                end
                callBack()
            end
        end
    end
    socketHelper:narrowBattleGetTeamInf(requestCallBack)
end

-- 请求 获取他人部队数据
function narrowBattleVoApi:requestOperateGetOtherTroop(callBack,uid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                if sData.data and sData.data.othertroops then
                    self:initTroops(sData.data.othertroops)
                end
                callBack()
            end
        end
    end
    socketHelper:narrowBattleGetOtherTroop(requestCallBack,uid)
end

-- 请求 获取战报数据
function narrowBattleVoApi:requestReportData(callBack,round,sence)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.report then
                self:addReportData(round, sence, sData.data.report)
            end
            if sData.data and sData.data.battlelog then
                self:addBattleLogData(round, sence, sData.data.battlelog)
            end
            if callBack then
                callBack()
            end
        end
    end
    if self:getReportData(round, sence) == nil then
        socketHelper:narrowBattleReportList(requestCallBack,round,sence)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求 获取排行榜数据
function narrowBattleVoApi:requestRankList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.ranklist then
                self.rankList = sData.data.ranklist
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:narrowBattleRankList(requestCallBack)
end

-- 获取战报数据
function narrowBattleVoApi:requestBattleReportData(callBack,reportId)
    local httpUrl="http://"..self.crossHost.."/tank-server/public/index.php/kuafu/narwar/report"
    local reqTb = {rid=reportId}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            self.battleDataList[reportId] = retData.data.report
            if callBack then
                callBack()
            end
        end
    end
end

-- 请求 领奖 个人击杀 小组段位排名
function narrowBattleVoApi:requestReward(callBack,rwdType,idx)
    if narrowBattleVoApi:checkMineSignUp() == false then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt6"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    if rwdType == 1 then
        socketHelper:narrowBattleKillReward(requestCallBack,idx)
    elseif rwdType == 2 then
        socketHelper:narrowBattleRankReward(requestCallBack,idx)
    end
end

-- 主界面
function narrowBattleVoApi:showMainDialog(layerNum)
    if self:checkOpenLv()==false then
        G_showTipsDialog(getlocal("port_scene_building_unlockTip",{getlocal("dockRefit_title"),self:getOpenLv()}))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleMainDialog"
        local td=narrowBattleMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("narrowBattle_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog,true)
end

-- 规则 奖励 排行 
function narrowBattleVoApi:showInfoDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleInfoDialog"
        local td=narrowBattleInfoDialog:new()
        local tabTb = {getlocal("ladder_help_subtitle_1_2"),getlocal("award"),getlocal("mainRank")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("narrowBattle_infoTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    showDialog()
end

-- 查看线路信息
function narrowBattleVoApi:showLineInfoDialog(layerNum)
    if allianceVoApi:checkIsHasAlliance() == false then
        G_showTipsDialog(getlocal("unionDrill_alliancePrompt"))
        do return end
    end
    if allianceVoApi:getAllianceLevel() < self:getCfg("allianceLevel") then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt4",{self:getCfg("allianceLevel")}))
        do return end
    end
    if self:getStatus() == 3 then -- 休赛期
        do return end
    end
    if self:getStatus() == 2 then -- 匹配期
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt5"))
        do return end
    end
    if self:getStatus() > 1 and self:getRoundInfo() == nil then -- 备战期，战斗期
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt8"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleLineInfoDialog"
        local td=narrowBattleLineInfoDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("narrowBattle_lineInfo"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestOperateGetTeamInfo(showDialog)
end

-- 设置部队
function narrowBattleVoApi:showSetTroopDialog(layerNum)
    if allianceVoApi:checkIsHasAlliance() == false then
        G_showTipsDialog(getlocal("unionDrill_alliancePrompt"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleSetTroopDialog"
        local td=narrowBattleSetTroopDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_hglx_lb3"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 商店
function narrowBattleVoApi:showShopDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleShopDialog"
        local td=narrowBattleShopDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("narrowBattle_shopTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 部队操作日志小界面
function narrowBattleVoApi:showOperateLogSD(layerNum)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleOperateLogSD"
        local td = narrowBattleOperateLogSD:new()
        local params = {width = 540, height = 720, layerNum = layerNum, titleStr = getlocal("narrowBattle_operateLog"), logList = list}
        td:init(params)
    end
    local function requestCallBack(list)
        showDialog(list)
    end
    narrowBattleVoApi:requestOperateLog(requestCallBack)
end

-- 部署信息
function narrowBattleVoApi:showTeamInfoDialog(layerNum,tabIdx)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTeamInfoDialog"
        local td=narrowBattleTeamInfoDialog:new()
        local tabTb = {getlocal("narrowBattle_line1"),getlocal("narrowBattle_line2"),getlocal("narrowBattle_line3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("narrowBattle_teamInfo"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick((tabIdx or 1) - 1)
    end
    self:requestOperateGetTeamInfo(showDialog)
end

-- 部队操作小界面
function narrowBattleVoApi:showTeamOperateSD(layerNum,memberData)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTeamOperateSD"
        local td = narrowBattleTeamOperateSD:new()
        local params = {width = 310, height = 310, layerNum = layerNum, memberData = memberData, bkg="TankInforPanel.png", bkgRect=CCRect(130, 50, 1, 1)}
        td:init(params)
    end
    showDialog()
end

-- 他人部队小界面
function narrowBattleVoApi:showOtherTroopsSD(layerNum,uid)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleOtherTroopsSD"
        local td = narrowBattleOtherTroopsSD:new()
        local params = {width = G_VisibleSizeWidth - 20, height = 800, layerNum = layerNum, titleStr = getlocal("fleet_slot_title"), displayTroop = troopData, }
        td:init(params)
    end
    self:requestOperateGetOtherTroop(showDialog,uid)
end

-- 赛况
function narrowBattleVoApi:showMatchSD(layerNum,parent)
    if allianceVoApi:checkIsHasAlliance() == false then
        G_showTipsDialog(getlocal("unionDrill_alliancePrompt"))
        do return end
    end
    if self:getStatus() == 1 then -- 报名期
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt2"))
        do return end
    end
    if self:getStatus() == 2 then -- 备战期（待匹配）
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt5"))
        do return end
    end
    if self:getRoundInfo() == nil then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt8"))
        do return end
    end
    if self:checkIsBye() == true then
        G_showTipsDialog(getlocal("narrowBattle_matchPrompt1"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleMatchSD"
        local td = narrowBattleMatchSD:new()
        local params = {parent = parent, width = 540, height = 720, layerNum = layerNum, titleStr = getlocal("narrowBattle_matchTitle")}
        td:init(params)
    end
    showDialog()
end

-- 小组排名
function narrowBattleVoApi:showMatchRankSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleMatchRankSD"
        local td = narrowBattleMatchRankSD:new()
        local params = {width = 540, height = 720, layerNum = layerNum, titleStr = getlocal("narrowBattle_gradeRwdHeader1")}
        td:init(params)
    end
    showDialog()
end

-- 战况回放
function narrowBattleVoApi:showMatchReplayDialog(layerNum,turn,idx)
    if self:getStatus() <= 2 then
        do return end
    end
    local function showDialog()
        if self:checkHasReplayData(turn,idx) == false then
            G_showTipsDialog(getlocal("narrowBattle_matchStatus4"))
            do return end
        end
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleMatchReplayDialog"
        local td=narrowBattleMatchReplayDialog:new(turn,idx)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("narrowBattle_matchReplay"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestReportData(showDialog,turn,idx)
end

-- 战况回放 结果展示小界面
function narrowBattleVoApi:showReplayResultSD(layerNum,turn,idx,parent,vsNumTb)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleReplayResultSD"
        local td = narrowBattleReplayResultSD:new()
        local params = {width = 590, height = 369, parent=parent, layerNum = layerNum, matchTurn = turn, turnIdx=idx, vsNumTb=vsNumTb, bkg="narrow_replay_resultBg.png", bkgRect=CCRect(0, 0, 590, 369)}
        td:init(params)
    end
    showDialog()
end

-- 战报
function narrowBattleVoApi:showReportDialog(layerNum,turn,idx)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleReportDialog"
        local td=narrowBattleReportDialog:new(turn,idx)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceWar_battleReport"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 退回设置部队的小界面
function narrowBattleVoApi:showTakeBackFleetSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleTakeBackFleetSD"
        local td = narrowBattleTakeBackFleetSD:new()
        local fleetTb = self:getTakeBackFleetData()
        local num = SizeOfTable(fleetTb)
        local height = 200 + math.ceil(num / 3) * 200
        local params = {width = 540, height = height, layerNum = layerNum, titleStr = getlocal("narrowBattle_takeBackFleet")}
        td:init(params)
    end
    showDialog()
end

-- 领取奖励小界面
function narrowBattleVoApi:showMatchRewardSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/narrowBattle/narrowBattleMatchRewardSD"
        local td = narrowBattleMatchRewardSD:new()
        local params = {width = 540, height = 720, layerNum = layerNum, titleStr = getlocal("award")}
        td:init(params)
    end
    showDialog()
end

function narrowBattleVoApi:getCfg(key)
    if key then
        return narrowBattleCfg[key]
    else
        return narrowBattleCfg
    end
end

-- 系统开启等级
function narrowBattleVoApi:getOpenLv()
    return narrowBattleVoApi:getCfg("levelLimit")
end

function narrowBattleVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

-- 开关开启的时间戳
function narrowBattleVoApi:getStartTime()
    local st = tonumber(G_getSwitch("narrowBattleSwitch")) or 0
    return st
end

-- 检查开关
function narrowBattleVoApi:checkSwitch()
    local st = self:getStartTime()
    if st and st > 0 and base.serverTime >= st then
        return true
    else
        return false
    end
end

function narrowBattleVoApi:checkOpen()
    if self:checkSwitch() == true and self:checkOpenLv() == true then
        return true
    end
    return false
end

function narrowBattleVoApi:checkNeedRefresh()
    return self.initTime == nil
end

-- 获取开关开启之后的第一个周一的零点时间
function narrowBattleVoApi:getOpenMondayTime()
    local st = self:getStartTime()
    local day = G_getFormatWeekDay(st)
    local firstDayTime = G_getWeeTs(st) 
    if day ~= self:getCfg("firstDay") then -- 不是周一，需要加上8-day的时间
        firstDayTime = firstDayTime + 86400 * (8 - day)
    end
    return firstDayTime
end

-- 获取本赛季第一天的零点时间和本轮序号
function narrowBattleVoApi:getCurTurnFirstDayTime()
    -- 开关开启之后，第一赛季的周一零点时间
    local st = self:getOpenMondayTime()
    local cur = base.serverTime
    local goneTime = cur - st
    local turn = math.ceil(goneTime / (86400 * self:getCfg("circleDays")))
    -- 加半天是为了取零点时间戳
    local curTurnOpenTime = st + (turn - 1) * 86400 * self:getCfg("circleDays") + (86400 * 0.5)
    curTurnOpenTime = G_getWeeTs(curTurnOpenTime)
    return curTurnOpenTime, turn
end

-- 获取当前比赛状态，剩余时间，总时间
function narrowBattleVoApi:getStatus()
    local st = self:getCurTurnFirstDayTime()
    local cur = base.serverTime
    local status, leftTime, totalTime = 0, 0, 0
    local time1 = st + self:getCfg("stage1Times") * 3600 -- 报名期截止时间
    local time2 = time1 + self:getCfg("stage2Times") * 3600 -- 匹配期截止时间
    local time3 = time2 -- 战斗期截止时间
    for k, v in pairs(self:getCfg("stage3Times")) do -- 每一轮备战+结果时间
        time3 = time3 + v * 3600 + self:getCfg("battleResultTimes") * 60 
    end
    local time4 = st + 86400 * self:getCfg("circleDays") -- 休赛期
    if cur < st then
    elseif cur < time1 then -- 报名期
        status = 1
        leftTime = time1 - cur
        totalTime = time1 - st
    elseif cur < time2 then -- 匹配期
        status = 2
        leftTime = time2 - cur
        totalTime = time2 - time1
    elseif cur < time3 then -- 战斗期
        local t1 = time2 -- 此轮开始时间
        local t2 = time2
        local t3 = time2
        for k, v in pairs(self:getCfg("stage3Times")) do
            t2 = t2 + v * 3600 -- 开战时间
            t3 = t2 + self:getCfg("battleResultTimes") * 60 -- 出结果时间
            if cur < t2 then -- 等待开战，第几轮备战期
                status = 10 * k + 1
                leftTime = t2 - cur
                totalTime = t2 - t1
                do break end
            elseif cur < t3 then -- 战斗中，第几轮战斗期
                status = 10 * k + 2
                leftTime = t3 - cur
                totalTime = t3 - t2
                do break end
            end
            t1 = t3 -- 将下一轮开始时间同步为本轮结束时间
            t2 = t3
        end
    elseif cur < time4 then -- 休赛期
        status = 3
        leftTime = time4 - cur
        totalTime = time4 - time3
    end
    return status, leftTime, totalTime
end

-- 获取当前比赛状态的文字描述
function narrowBattleVoApi:getStatusStr()
    local str
    local status, leftTime, totalTime = self:getStatus()
    if status > 10 then
        local turn = math.floor(status / 10)
        local subStatus = status % 10
        str = getlocal("narrowBattle_status"..(3+subStatus),{turn})
    else
        str = getlocal("narrowBattle_status"..status)
    end
    return str, GetTimeStrForFleetSlot(leftTime)
end

-- 通过星星算出段位和段位等级
function narrowBattleVoApi:getGradeByStar(star)
    local cfg = self:getCfg("groupList")
    local grade, gradeLv = 1, 1
    for k, v in pairs(cfg) do
        if v.stars[2] == -1 then
            if star >= v.stars[1] then
                grade = v.group
                gradeLv = nil  -- 最后一档没有段位等级
            end
        elseif star >= v.stars[1] and star <= v.stars[2] then
            grade = v.group
            gradeLv = v.groupLv
        end
    end
    return grade, gradeLv
end

-- 获取所在军团的上个赛季总星星数
function narrowBattleVoApi:getMyStarLast()
    local bRet = 0
    if self.starData then
        if self.starData[1] and tonumber(self.starData[1]) then
            bRet = tonumber(self.starData[1]) -- 上一赛季的星星数
        end
    end
    return bRet
end

-- 获取所在军团的总星星数（最新）
function narrowBattleVoApi:getMyStar()
    local bRet = 0
    if self.starData then
        if self:checkIsTheLastFightting() == true then -- 第五轮战斗中显示旧星星数，此时后端已生成战斗结果数据，所以前端需要先用旧的，战斗结束换成新数据
            return self:getMyStarLast()
        end
        if self.starData[2] and tonumber(self.starData[2]) then
            bRet = tonumber(self.starData[2]) -- 本赛季最新的星星数
        end
    end
    return bRet
end

-- 获取所在军团的段位
function narrowBattleVoApi:getMyGrade()
    local grade, gradeLv = self:getGradeByStar(self:getMyStar())
    return grade, gradeLv
end

function narrowBattleVoApi:getGradeCfg(star)
    local grade, gradeLv = self:getGradeByStar(star)
    local cfg = self:getCfg("groupList")
    for k, v in pairs(cfg) do
        if v.group == grade and v.groupLv == gradeLv then
            return v
        end
    end
end

-- 获取段位展示的星星数量
function narrowBattleVoApi:getStarOfGrade(star)
    local cfg = self:getGradeCfg(star)
    if cfg then
        return star - cfg.stars[1]
    end
    return 0
end

-- 获取此段位星星数量配置，大师段位无上限
function narrowBattleVoApi:getGradeStarNum(star)
    local cfg = self:getGradeCfg(star)
    if cfg and cfg.showStar then
        return cfg.showStar
    end
    return 0
end

function narrowBattleVoApi:getGradePic(grade)
    return "narrow_grade_icon_"..grade..".png"
end

function narrowBattleVoApi:getGradeStr(grade)
    return getlocal("narrowBattle_grade"..grade)
end

function narrowBattleVoApi:getGradeLvStr(groupLv)
    if groupLv == nil then
        return ""
    end
    return getlocal("narrowBattle_gradeLv"..groupLv)
end

function narrowBattleVoApi:getGradeAndLvStr(grade,groupLv)
    local str = ""
    if G_isGermony() == true then
        str = " "
    end
    return self:getGradeStr(grade)..str..self:getGradeLvStr(groupLv)
end

function narrowBattleVoApi:getGradeStarStr(grade,groupLv,star)
    local str = getlocal("narrowBattle_gradeStarRankStr",{self:getGradeAndLvStr(grade,groupLv), star})
    return str
end

-- 是否是大师段位
function narrowBattleVoApi:checkMyGradeIsMax()
    local grade = self:getMyGrade()
    return grade == 6
end

function narrowBattleVoApi:getJoinNeedStr()
    local needLv = self:getCfg("allianceLevel")
    local needPerson = self:getCfg("membersLimit")
    local curPerson = self:getStatus() == 3 and 0 or self:getApplyPersonNum()
    return getlocal("narrowBattle_joinNeed2",{needLv,needPerson,curPerson})
end

-- 规则文字
function narrowBattleVoApi:getHelpContentList(showType)
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "narrowBattle_help"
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
                            if titleIndex==2 and subtitleIndex==1 and contentIndex==4 then
                                param = {self:getCfg("branchMembers")}
                            elseif titleIndex==2 and subtitleIndex==1 and contentIndex==5 then
                                param = {self:getCfg("allianceLevel"),self:getCfg("membersLimit")}
                            elseif titleIndex==2 and subtitleIndex==4 and contentIndex==3 then
                                param = self:getCfg("score")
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

function narrowBattleVoApi:getRankList()
    return self.rankList
end

function narrowBattleVoApi:getGradeStarStrAndRank()
    local list = self:getRankList()
    local s, r = nil, nil
    if list then
        for k, v in pairs(list) do
            if G_checkIsSameNumber(base.curZoneID, v[1]) and G_checkIsSameNumber(playerVoApi:getPlayerAid(), v[2]) then
                r = k
                s = v[4] or 0
            end
        end
    end
    -- 未上榜
    if s == nil then
        s = self:getMyStar()
    end
    local grade, gradeLv = self:getGradeByStar(s)
    s = self:getStarOfGrade(s)
    return self:getGradeStarStr(grade, gradeLv, s), r
end

function narrowBattleVoApi:getMyTroopData()
    local bRet = {}
    if self.troopInfo and self.troopInfo then
        bRet = self.troopInfo
    end
    return bRet
end

function narrowBattleVoApi:initTroops(otherData)
    local tmpTroop = otherData ~= nil and otherData or self:getMyTroopData()
    local troopType = otherData ~= nil and G_troopType_narrowBattle_other or G_FIGHT_TYPE_narrowBattle
    if tmpTroop.fleetInfo then
        for k, v in pairs(tmpTroop.fleetInfo) do
            local fleetNum = v[2] or 0
            if tmpTroop.new and tmpTroop.new[k] then
                fleetNum = tmpTroop.new[k] or 0
            end
            fleetNum = tonumber(fleetNum) or 0
            if v and v[1] and fleetNum > 0 then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopType,k,tid,fleetNum)
            else
                tankVoApi:deleteTanksTbByType(troopType,k)
            end
        end
    else
        for i=1,6 do
            tankVoApi:deleteTanksTbByType(troopType,i)
        end
    end

    if tmpTroop.hero then
        for k, v in pairs(tmpTroop.hero) do
            heroVoApi:setTroopsByPos(k,v,troopType)
        end
    else
        for i=1,6 do
            heroVoApi:deletTroopsByPos(i,troopType)
        end
    end

    if tmpTroop.heroList then
        heroVoApi:setHeroListForDisplay(troopType,tmpTroop.heroList)
    end

    if tmpTroop.equip then
        superEquipVoApi:setBattleEquip(troopType,tmpTroop.equip)
    else
        superEquipVoApi:setBattleEquip(troopType,nil)
    end

    if tmpTroop.plane then
        planeVoApi:setBattleEquip(troopType,tmpTroop.plane)
    else
        planeVoApi:setBattleEquip(troopType,nil)
    end

    if tmpTroop.sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopType,tmpTroop.sequipSkill)
    else
        redEquipVoApi:setBattleEquipSkill(troopType,nil)
    end

    if tmpTroop.aitroops then
        AITroopsFleetVoApi:setAITroopsByType(troopType, tmpTroop.aitroops)
    else
        AITroopsFleetVoApi:setAITroopsByType(troopType, {0,0,0,0,0,0})
    end

    GF_setTroops(troopType, tmpTroop)

    if tmpTroop.airship == nil then
        warAirShipTroopsVoApi:setAirShipId(troopType, nil)
    end

    if tmpTroop.mecha == nil then
        mechaTroopsVoApi:setMechaId(troopType, nil)
    end
end

function narrowBattleVoApi:getApplyData(lineId)
    if self.applyinfo then
        if lineId then
            return self.applyinfo[lineId]
        else
            return self.applyinfo
        end
    end
end
  
-- 已报名多少人
function narrowBattleVoApi:getApplyPersonNum()
    local data = self:getApplyData()
    local bRet = 0
    if data then
        for k, v in pairs(data) do
            bRet = bRet + #v
        end
    end
    return bRet
end

function narrowBattleVoApi:getCurLineId()
    return self.curLineId
end

function narrowBattleVoApi:getShopList()
    local cfg = self:getCfg("shopList")
    return cfg[self:getShopVersion()]
end

function narrowBattleVoApi:getShopLeftNum(key)
    local cfg = self:getShopList()[key]
    if cfg and cfg.limit then
        return cfg.limit - self:getShopBuyNum(key)
    end
    return 99999999
end

function narrowBattleVoApi:getShopBuyNum(key)
    local num = 0
    if self.userInfo and self.userInfo.b and self.userInfo.b[key] then
        num = self.userInfo.b[key]
    end
    return num
end

function narrowBattleVoApi:getShopVersion()
    local cfg = self:getCfg("shopList")
    local bRet = #cfg
    if self.userInfo and self.userInfo.shop then
        bRet = self.userInfo.shop
    end
    return bRet
end

function narrowBattleVoApi:getCoinItem()
    local item = FormatItem(self:getCfg("shopProp"))[1]
    return item
end

function narrowBattleVoApi:getCoinNum()
    return self.coinNum or 0
end

function narrowBattleVoApi:setCoinNum(num)
    self.coinNum = num
end

function narrowBattleVoApi:getShopRefreshLeftTime()
    local st = self:getCurTurnFirstDayTime()
    local et = st + 86400 * self:getCfg("circleDays")
    return et - base.serverTime
end

-- 本轮是否轮空
function narrowBattleVoApi:checkIsBye()
    local bRet = false
    if self.groupInfo and G_checkIsSameString(self.groupInfo.status, 2) then
        bRet = true
    end
    return bRet
end

-- 获取小组内所有军团的数据
function narrowBattleVoApi:getRoundInfo()
    if self.groupInfo and self.groupInfo.roundinfo and self.groupInfo.roundinfo.info then
        return self.groupInfo.roundinfo.info
    end
end

-- 获取对战轮次结果数据
function narrowBattleVoApi:getRoundResultData()
    if self.groupInfo and self.groupInfo.roundinfo and self.groupInfo.roundinfo.rinfo then
        return self.groupInfo.roundinfo.rinfo
    end
end

-- 获取某一路的人员列表
function narrowBattleVoApi:getTeamMemberList(lineId)
    local bRet = {{},{}} -- 1=参战正式名单，2=超出人数上限的
    local list = self:getApplyData(lineId)
    if list then
        local numLimit = self:getCfg("branchMembers")
        local tmpTb = {}
        for k, v in pairs(list) do -- 此路线所有人列表
            local memberInfo = self:getMemberInfo(v)
            if memberInfo then
                local vo = {}
                vo.pic = memberInfo[1]
                vo.bpic = memberInfo[2]
                vo.apic = memberInfo[3]
                vo.fight = tonumber(memberInfo[4])
                vo.name = memberInfo[5]
                vo.uid = tonumber(v)
                table.insert(tmpTb, vo)
            end
        end

        local function sortHandler(a,b)
            if a.fight == b.fight then
                return a.uid < b.uid
            else
                return a.fight < b.fight
            end
            return false
        end
        table.sort(tmpTb, sortHandler) -- 按战力从小到大排队
        
        local beyondNum = #tmpTb - numLimit
        beyondNum = beyondNum < 0 and 0 or beyondNum
        for k, v in pairs(tmpTb) do
            if k <= beyondNum then
                table.insert(bRet[2], v)
            else
                v.idx = k - beyondNum
                table.insert(bRet[1], v)
            end
        end
    end
    return bRet
end

function narrowBattleVoApi:getUserOfLine(uid,lineId)
    if lineId then
        local tmp = self:getApplyData(lineId)
        if tmp then
            for k, v in pairs(tmp) do
                if tonumber(v) == tonumber(uid) then
                    return lineId
                end
            end
        end
    else
        local tmp = self:getApplyData()
        if tmp then
            for k, v in pairs(tmp) do
                for kk, vv in pairs(v) do
                    if tonumber(vv) == tonumber(uid) then
                        return k
                    end
                end
            end
        end
    end
end

-- 检查此路是否有自己
function narrowBattleVoApi:checkTeamHasMine(lineId)
    local bRet = nil
    local l = self:getUserOfLine(playerVoApi:getUid(),lineId)
    return l == lineId
end

function narrowBattleVoApi:getMemberInfo(uid)
    if self.memberList then
        return self.memberList[tostring(uid)]
    end
end

function narrowBattleVoApi:addMyDataToMemberInfo()
    if self.memberList == nil then
        self.memberList = {}
    end
    local vo = {}
    vo[1] = playerVoApi:getPic()
    local picOther = playerVoApi:getPicOther()
    vo[2] = picOther[1]
    vo[3] = picOther[2]
    vo[4] = playerVoApi:getPlayerPower()
    vo[5] = playerVoApi:getPlayerName()
    self.memberList[tostring(playerVoApi:getUid())] = vo
end

-- 获取线路有多少人
function narrowBattleVoApi:getLineMemerNum(lineId)
    local data = self:getApplyData(lineId) or {}
    local bRet = #data
    return bRet, self:getCfg("branchMembers")
end

-- 获取线路总战力
function narrowBattleVoApi:getLineMemberTotalFight(lineId)
    local bRet = 0
    local list = self:getApplyData(lineId)
    if list then
        for k, v in pairs(list) do
            local memberInfo = self:getMemberInfo(v)
            if memberInfo then
                bRet = bRet + tonumber(memberInfo[4])
            end
        end
    end
    return bRet
end

function narrowBattleVoApi:getMatchCellNumByTurn(turn)
    if self:checkIsBye() == true then
        return 0
    end
    local list = self:getRoundInfo()
    if list then
        local num = #list
        local cfg = self:getCfg("marchIndex"..num)
        if cfg and cfg[turn] then
            return #(cfg[turn])
        end
    end
    return 0
end

function narrowBattleVoApi:getMatchCellData(turn,idx)
    if self:checkIsBye() == true then
        return nil
    end
    local list = self:getRoundInfo()
    if list then
        local num = #list
        local cfg = self:getCfg("marchIndex"..num)
        if cfg and cfg[turn] and cfg[turn][idx] then
            local tmp = cfg[turn][idx]
            return list[tmp[1]], list[tmp[2]]
        end
    end
end

-- 添加军团旗帜
function narrowBattleVoApi:addAllianceFlag(parent, flagInfo, sx, height, sy)
    local allianceFlagInfo = {1,1,1,1}
    if flagInfo and type(flagInfo) == "table" then
        for k,v in pairs(flagInfo) do
            allianceFlagInfo[k] = v
        end
    end
    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceFlagInfo[1],allianceFlagInfo[2],allianceFlagInfo[3],allianceFlagInfo[4])
    if allianceSp then
        local midW=G_getW(allianceSp)*0.5
        local h = height or G_getH(parent)
        local scale=(h-25)/G_getH(allianceSp)
        allianceSp:setScale(scale)
        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
        allianceSp:setPosition(sx, sy or (h*0.5-5))
        parent:addChild(allianceSp, 2)

        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
        allianceSp:addChild(allianceIcon,1)

        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
    end
    return allianceSp
end

-- 获取战斗轮次的状态
-- 1=未开始（倒计时），2=进行中，3=已结束
function narrowBattleVoApi:getMatchStatusByTurn(turn)
    local turnFirstTime = self:getCurTurnFirstDayTime()
    local cfg = self:getCfg("battleTime")[turn]
    local time1 = turnFirstTime + (cfg[1] - 1) * 86400 + cfg[2] * 3600 -- 战斗开始
    local time2 = time1 + self:getCfg("battleResultTimes") * 60 -- 战斗结束
    if base.serverTime < time1 then
        return 1, time1 - base.serverTime
    elseif base.serverTime < time2 then
        return 2, time2 - base.serverTime
    else
        return 3, 0
    end
end

-- 获取小组排名列表
function narrowBattleVoApi:getMatchRankList()
    local list = G_clone(self:getRoundInfo() or {})
    local function sortHandler(a,b)
        if a and b then
            if a[4] == b[4] then -- 分数相同
                if a[5] == b[5] then -- 旗帜相同
                    if a[6] == b[6] then -- 击杀数相同
                        return a[2] < b[2] -- 军团id
                    else
                        return a[6] > b[6]
                    end
                else
                    return a[5] > b[5]
                end
            else
                return a[4] > b[4]
            end
        end
        return false
    end
    table.sort(list,sortHandler)
    return list
end

function narrowBattleVoApi:getMatchWinnerByTurn(turn,idx)
    if turn == self:getCurTurnIdx() and self:getBattleSubStatus() == 2 then
        return nil
    end
    local rData = self:getRoundResultData()
    if rData and rData[turn] and rData[turn][idx] then
        local data = rData[turn][idx]
        return data[1]
    end
end

-- 胜利方旗帜数（赢了几条路）
function narrowBattleVoApi:getMatchWinnerQiZhiNum(turn,idx)
    local rData = self:getRoundResultData()
    if rData and rData[turn] and rData[turn][idx] then
        local data = rData[turn][idx]
        return tonumber(data[2]) or 0
    end
    return 0
end

-- 战败方旗帜数（赢了几条路）
function narrowBattleVoApi:getMatchLoserQiZhiNum(turn,idx)
    local rData = self:getRoundResultData()
    if rData and rData[turn] and rData[turn][idx] then
        local data = rData[turn][idx]
        return tonumber(data[3]) or 0
    end
    return 0
end

-- 获取该军团在小组内的序号（后端返回的数组下标）
function narrowBattleVoApi:getMatchAllianceIdx(aData)
    if aData then
        local list = self:getRoundInfo()
        if list then
            for k, v in pairs(list) do
                if G_checkIsSameNumber(v[1], aData[1]) and G_checkIsSameNumber(v[2], aData[2]) then
                    return k, v
                end
            end
        end
    end
end

function narrowBattleVoApi:addReportData(matchTurn, turnIdx, data)
    if self.reportList == nil then
        self.reportList = {}
    end
    if self.reportList[matchTurn] == nil then
        self.reportList[matchTurn] = {}
    end
    self.reportList[matchTurn][turnIdx] = data
end

-- 添加战况回放的日志数据（report里面不够的）
function narrowBattleVoApi:addBattleLogData(matchTurn, turnIdx, data)
    if self.battleLogList == nil then
        self.battleLogList = {}
    end
    if self.battleLogList[matchTurn] == nil then
        self.battleLogList[matchTurn] = {}
    end
    self.battleLogList[matchTurn][turnIdx] = data
end

function narrowBattleVoApi:getReportData(matchTurn, turnIdx)
    if self.reportList and self.reportList[matchTurn] and self.reportList[matchTurn][turnIdx] then
        return self.reportList[matchTurn][turnIdx]
    end
end

function narrowBattleVoApi:getBattleLogData(matchTurn, turnIdx)
    if self.battleLogList and self.battleLogList[matchTurn] and self.battleLogList[matchTurn][turnIdx] then
        return self.battleLogList[matchTurn][turnIdx]
    end
end

function narrowBattleVoApi:getReportPlayData(matchTurn, turnIdx, replayFlag)
    if self.playDataList and self.playDataList[matchTurn] and self.playDataList[matchTurn][turnIdx] and replayFlag ~= true then
        return self.playDataList[matchTurn][turnIdx]
    end    
    local bRet = {}
    local data = self:getReportData(matchTurn, turnIdx)
    if data then
        for lineId, v in pairs(data) do
            if bRet[lineId] == nil then
                bRet[lineId] = {}
            end
            local maxTurn = #v
            local idxTb = {{1,nil,0,1},{1,nil,0,1}} -- 第一位是军团序号，第二位是军团id，第三位是已攻击次数，第四位是血量(0~1)
            for kk, vv in pairs(v) do
                local vo = {}
                vo.rid = tonumber(vv[1]) -- 战报唯一id
                vo.winner = vv[9] == 1 and 1 or 2 -- 胜利方
                vo.userList = {} -- 玩家数据，第1位在左侧，为进攻方
                for i = 1, 2, 1 do
                    local userData = {}
                    userData.pic = vv[1 + (i-1)*8 + 1]
                    userData.apic = vv[1 + (i-1)*8 + 2]
                    userData.bpic = vv[1 + (i-1)*8 + 3]
                    userData.fight = vv[1 + (i-1)*8 + 4]
                    userData.name = vv[1 + (i-1)*8 + 5]
                    userData.uid = vv[1 + (i-1)*8 + 6]
                    userData.id = i -- 1=进攻方，2=防守方
                    userData.lastHp = idxTb[i][4] -- 本回合初始血量
                    userData.hp = (tonumber(vv[1 + (i-1)*8 + 7]) or 0) -- 本回合被攻击后剩余血量
                    if idxTb[i][2] == nil then
                        idxTb[i][2] = userData.uid
                        idxTb[i][4] = userData.hp -- 打完之后记录当前血量
                    else
                        if G_checkIsSameString(idxTb[i][2], userData.uid) == true and idxTb[i][3] < 3 then
                            idxTb[i][3] = idxTb[i][3] + 1 -- 已攻击次数+1
                            userData.hp = userData.hp * userData.lastHp -- 每次战损比都是从1开始算的，所以需要乘以上一次的战损比
                            idxTb[i][4] = userData.hp -- 打完之后记录当前血量
                        else
                            -- 换人了
                            idxTb[i][1] = idxTb[i][1] + 1 -- 序号+1
                            idxTb[i][2] = userData.uid -- 更新uid
                            idxTb[i][3] = 0 -- 重置已攻击次数
                            userData.lastHp = 1 -- 本回合初始血量
                            idxTb[i][4] = userData.hp -- 打完之后记录当前血量
                        end
                    end
                    userData.idx = idxTb[i][1] -- 玩家序号
                    userData.lastFire = idxTb[i][3] -- 本回合初始的已攻击次数
                    userData.fire = userData.lastFire + 1 -- 本回合结束的已攻击次数
                    table.insert(vo.userList, userData)
                end
                table.insert(bRet[lineId], vo)

                if replayFlag == true and kk == maxTurn and vo.winner then
                    local winnerUserData = vo.userList[vo.winner]
                    if winnerUserData and winnerUserData.fire >= self:getCfg("fightTimes") then
                        local logData = self:getBattleLogData(matchTurn, turnIdx)
                        local vsTeamId = 3 - vo.winner
                        if logData and logData[2+vsTeamId] and logData[2+vsTeamId][lineId] and SizeOfTable(logData[2+vsTeamId][lineId]) > 0 then
                            table.insert(bRet[lineId], {isSpecial = true})
                        end
                    end
                end
            end
        end
    end
    if replayFlag ~= true then
        if self.playDataList == nil then
            self.playDataList = {}
        end
        if self.playDataList[matchTurn] == nil then
            self.playDataList[matchTurn] = {}
        end
        if self.playDataList[matchTurn][turnIdx] == nil then
            self.playDataList[matchTurn][turnIdx] = {}
        end
        self.playDataList[matchTurn][turnIdx] = bRet
    end
    return bRet
end

function narrowBattleVoApi:getBattleLogFormatData(matchTurn,turnIdx)
    if self.logPlayDataList and self.logPlayDataList[matchTurn] and self.logPlayDataList[matchTurn][turnIdx] then
        return self.logPlayDataList[matchTurn][turnIdx]
    end
    if self.logPlayDataList == nil then
        self.logPlayDataList = {}
    end
    if self.logPlayDataList[matchTurn] == nil then
        self.logPlayDataList[matchTurn] = {}
    end
    if self.logPlayDataList[matchTurn][turnIdx] == nil then
        self.logPlayDataList[matchTurn][turnIdx] = {}
    end
    -- 补充数据，此处添加的所有回合数据，均为发生战斗，只为了占位
    local logData = self:getBattleLogData(matchTurn, turnIdx)
    local playData = self:getReportPlayData(matchTurn, turnIdx)
    if logData then
        for lineId = 1, self:getCfg("branchs"), 1 do
            if self.logPlayDataList[matchTurn][turnIdx][lineId] == nil then
                self.logPlayDataList[matchTurn][turnIdx][lineId] = {}
            end
            local idxTb = {{1,nil,0,1},{1,nil,0,1}} -- 第一位是军团序号，第二位是军团id，第三位是已攻击次数，第四位是血量(0~1)
            local len = #(playData[lineId])
            local lastData = playData[lineId][len]
            if lastData and lastData.userList then
                for k, v in pairs(lastData.userList) do
                    idxTb[k][1] = v.idx
                    idxTb[k][2] = v.uid
                    idxTb[k][3] = v.fire
                    idxTb[k][4] = v.hp
                end
            end
            local len1 = 0 -- 进攻方剩余人员数据长度
            if logData[3] and logData[3][lineId] then
                len1 = #logData[3][lineId]
            end
            local len2 = 0 -- 防守方剩余人员数据长度
            if logData[4] and logData[4][lineId] then
                len2 = #logData[4][lineId]
            end
            local personMaxNum = len1 > len2 and len1 or len2 -- 取最大值
            -- 按照人数添加数据
            for k = 1, personMaxNum, 1 do
                local vo = {}
                vo.userList = {} -- 玩家数据，第1位在左侧，为进攻方
                for i = 1, 2, 1 do
                    local vv = nil
                    if logData[i+2] and logData[i+2][lineId] and logData[i+2][lineId][k] then
                        vv = logData[i+2][lineId][k]
                    end
                    if vv then
                        local userData = {}
                        -- userData.pic = vv[1 + (i-1)*8 + 1]
                        -- userData.apic = vv[1 + (i-1)*8 + 2]
                        -- userData.bpic = vv[1 + (i-1)*8 + 3]
                        -- userData.fight = vv[1 + (i-1)*8 + 4]
                        userData.uid = vv[1]
                        userData.name = vv[2]
                        userData.id = i -- 1=进攻方，2=防守方
                        userData.lastHp = 1 -- idxTb[i][4] -- 本回合初始血量
                        -- userData.hp = tonumber(vv[1 + (i-1)*8 + 7]) or 0 -- 本回合被攻击后剩余血量
                        userData.lastFire = 0 -- idxTb[i][3] -- 本回合初始的已攻击次数
                        if idxTb[i][2] == nil then
                            idxTb[i][2] = userData.uid
                        else
                            idxTb[i][1] = idxTb[i][1] + 1
                            idxTb[i][2] = userData.uid
                            idxTb[i][3] = 0
                            idxTb[i][4] = 1
                        end
                        userData.idx = idxTb[i][1] -- 玩家序号
                        -- userData.fire = userData.lastFire + 1 -- 本回合结束的已攻击次数
                        vo.userList[i] = userData
                    end
                end
                table.insert(self.logPlayDataList[matchTurn][turnIdx][lineId], vo)
            end
        end
    end
    return self.logPlayDataList[matchTurn][turnIdx]
end

function narrowBattleVoApi:getReplayPersonTotalNum(matchTurn,turnIdx,lineId,teamId)
    if self.replayPersonNumList and self.replayPersonNumList[matchTurn] and self.replayPersonNumList[matchTurn][turnIdx] and self.replayPersonNumList[matchTurn][turnIdx][lineId] and self.replayPersonNumList[matchTurn][turnIdx][lineId][teamId] then
        return self.replayPersonNumList[matchTurn][turnIdx][lineId][teamId]
    end
    if self.replayPersonNumList == nil then
        self.replayPersonNumList = {}
    end
    if self.replayPersonNumList[matchTurn] == nil then
        self.replayPersonNumList[matchTurn] = {}
    end
    if self.replayPersonNumList[matchTurn][turnIdx] == nil then
        self.replayPersonNumList[matchTurn][turnIdx] = {}
    end
    -- 补充数据，第1、2位为双方总人数列表
    local logData = self:getBattleLogData(matchTurn, turnIdx)
    if logData then
        for i = 1, self:getCfg("branchs"), 1 do
            if self.replayPersonNumList[matchTurn][turnIdx][i] == nil then
                self.replayPersonNumList[matchTurn][turnIdx][i] = {0, 0}
            end
            for t = 1, 2, 1 do
                if logData[t] and logData[t][i] then
                    self.replayPersonNumList[matchTurn][turnIdx][i][t] = logData[t][i]
                end
            end
        end 
    end
    local bRet = 0
    if self.replayPersonNumList and self.replayPersonNumList[matchTurn] and self.replayPersonNumList[matchTurn][turnIdx] and self.replayPersonNumList[matchTurn][turnIdx][lineId] and self.replayPersonNumList[matchTurn][turnIdx][lineId][teamId] then
        bRet = self.replayPersonNumList[matchTurn][turnIdx][lineId][teamId]
    end
    return bRet
end

-- 获取战况回放结算面板的数据
function narrowBattleVoApi:getReplayResultDetailData(matchTurn,turnIdx)
    local vsNumTb = {{{0,nil},{0,nil}},{{0,nil},{0,nil}},{{0,nil},{0,nil}}}
    for lineId = 1, self:getCfg("branchs"), 1 do
        for teamId = 1, 2, 1 do
            if vsNumTb[lineId][teamId][2] == nil then
                vsNumTb[lineId][teamId][2] = self:getReplayPersonTotalNum(matchTurn,turnIdx,lineId,teamId)
            end
            local logDataList = narrowBattleVoApi:getBattleLogFormatData(matchTurn,turnIdx)
            if logDataList and logDataList[lineId] then -- 先判断是否有未发生战斗的人员
                local noBattlePersonNum = 0 -- 未发生战斗人员数量
                for k, v in pairs(logDataList[lineId]) do
                    if v.userList and v.userList[teamId] then
                        noBattlePersonNum = noBattlePersonNum + 1
                    end
                end
                if noBattlePersonNum > 0 then -- 有未战斗人员
                    vsNumTb[lineId][teamId][1] = noBattlePersonNum -- 未战斗人员全属于剩余人数
                    -- 检查是否发生战斗
                    local playDataList = self:getReportPlayData(matchTurn,turnIdx)
                    if playDataList and playDataList[lineId] and #playDataList[lineId] > 0 then -- 这个路线发生战斗,那说明最后一次战斗人员胜利了，人数+1
                        vsNumTb[lineId][teamId][1] = vsNumTb[lineId][teamId][1] + 1
                    end
                else
                    -- 没有未战斗人员，检查最后一次战斗人员是否失败
                    local playDataList = self:getReportPlayData(matchTurn,turnIdx)
                    if playDataList and playDataList[lineId] then -- 这个路线发生战斗
                        local lastTurnData = playDataList[lineId][#(playDataList[lineId])]
                        -- 最后一个人胜利了，并且不是连战3场，那么算数，+1
                        if lastTurnData and G_checkIsSameNumber(lastTurnData.winner, teamId) == true then
                            local userVo = lastTurnData.userList[teamId]
                            if userVo and userVo.fire and userVo.fire < self:getCfg("fightTimes") then
                                vsNumTb[lineId][teamId][1] = 1 
                            end
                        end
                    end
                end
            end
        end
    end
    return vsNumTb
end

function narrowBattleVoApi:playBattle(layerNum,reportId)
    if self.battleDataList == nil then
        self.battleDataList = {}
    end
    reportId = tostring(reportId)
    local function showBattleScene()
        local data = self.battleDataList[reportId]
        if data then
            local battleData={data={report=data},isReport=true}
            battleScene:initData(battleData)
        end
    end
    if self.battleDataList[reportId] == nil then
        self:requestBattleReportData(showBattleScene,reportId)
    else
        showBattleScene()
    end
end

function narrowBattleVoApi:getGradeEffPlistId(grade)
    if grade < 5 then
        return 1
    else
        return 2
    end
end

function narrowBattleVoApi:getGradeEffPicId(grade)
    local tmp = {1,1,2,2,3,4}
    return tmp[grade] or 1
end

function narrowBattleVoApi:checkCanTakeBackFleet()
    return self.takeBackFlag
end

function narrowBattleVoApi:getTakeBackFleetData()
    return self.takeBackFleets
end

function narrowBattleVoApi:checkKillCanReward(idx)
    if self.userInfo and self.userInfo.kr then
        local time = self.userInfo.kr[idx] or 0
        if time > 0 then
            return false
        end
    end
    return true
end

function narrowBattleVoApi:getMatchRewardList()
    local bRet = {}
    if self.userInfo and self.userInfo.kills then
        local cfg = self:getCfg("rewardList")
        local function getCfg(num)
            for k, v in pairs(cfg) do
                if v.killNums == num then
                    return v
                end
            end
        end
        for k, v in pairs(self.userInfo.kills) do
            if k == self:getCurTurnIdx() and self:getBattleSubStatus() == 2 then
            else
                local killCfg = getCfg(v)
                if killCfg then
                    local vo = {}
                    vo.id = k -- 第几轮
                    vo.rwdType = 1 -- 击杀奖励
                    vo.killNum = v
                    vo.realKill = 0
                    if self.userInfo.ckill and self.userInfo.ckill[vo.id] then
                        vo.realKill = tonumber(self.userInfo.ckill[vo.id]) or 0
                    end
                    vo.canReward = self:checkKillCanReward(k)
                    vo.reward = FormatItem(killCfg.r, nil, true)
                    table.insert(bRet, vo)
                end
            end
        end
    end

    local myMatchRank = self:getMyAllianceMatchRank()
    if myMatchRank ~= nil and self:checkMineSignUp() and self:checkIsTheLastFightting() ~= true then
        -- 获取上个赛季的星星数量，本赛季奖励按照上个赛季的段位领取
        local lastStarNum = self:getMyStarLast()
        local lastGrade = self:getGradeByStar(lastStarNum)
        local gradeRankCfg = self:getCfg("groupRankList")[lastGrade]
        for k, v in pairs(gradeRankCfg) do
            if myMatchRank >= v.rank[1] and myMatchRank <= v.rank[2] then
                local vo = {}
                vo.rwdType = 2 -- 段位奖励
                vo.grade = lastGrade
                vo.star = lastStarNum
                vo.rank = myMatchRank
                vo.addStar = v.addStar
                vo.canReward = self:checkMatchRankCanReward()
                vo.reward = FormatItem(v.r, nil, true)
                table.insert(bRet, vo)
                do break end
            end
        end
    end
    return bRet
end

-- 获取小组段位排名
function narrowBattleVoApi:getMyAllianceMatchRank()
    if self:getStatus() ~= 3 then -- 休赛期才展示
        do return end
    end
    if self:checkIsBye() then -- 轮空就是第一名
        return 1
    end
    local rankList = self:getMatchRankList()
    if rankList then
        for k, v in pairs(rankList) do
            if G_checkIsSameNumber(base.curZoneID, v[1]) and G_checkIsSameNumber(playerVoApi:getPlayerAid(), v[2]) then
                return k
            end
        end
    end
end

-- 检查小组排名奖励是否已经领取
function narrowBattleVoApi:checkMatchRankCanReward()
    if self.userInfo and self.userInfo.rts and self.userInfo.rts > 0 then
        return false
    end
    return true
end

function narrowBattleVoApi:checkCanReward()
    local bRet = false
    if self.initTime == nil then
        return bRet
    end
    if self:checkMineSignUp() == false then
        return bRet
    end
    local bType = {{}, 0}
    local cfg = self:getCfg("rewardList")
    if self.userInfo and self.userInfo.kills then
        for k, v in pairs(self.userInfo.kills) do
            if k == self:getCurTurnIdx() and self:getBattleSubStatus() == 2 then
            else
                if type(v) == "number" and self:checkKillCanReward(k) == true then
                    bRet = true
                    table.insert(bType[1], k)
                end
            end
        end
    end
    
    if self:getStatus() == 3 then
        local rank = self:getMyAllianceMatchRank()
        if rank and self:checkMatchRankCanReward() == true then
            bRet = true
            bType[2] = rank
        end
    end
    return bRet, bType
end

-- 查看自己是否已经报名
function narrowBattleVoApi:checkMineSignUp()
    local troop = self:getTakeBackFleetData()
    if troop and next(troop) then
    else
        return false
    end
    local lineId = self:getCurLineId()
    if lineId and lineId > 0 and self.troopInfo and SizeOfTable(self.troopInfo) > 0 then
        return true
    end
    return false
end

-- 过滤掉5.5级以下的船
-- troopType:此参数非空，则需要增加已兑换的船
function narrowBattleVoApi:fleetFilter(troop,troopType)
    local lv = self:getCfg("troopLevel")
    local bRet = {}
    for k,v in pairs(troop) do
        local cfg = tankCfg[k]
        if cfg.troopLevel >= lv then
            bRet[k] = v
        end
    end
    return bRet
end

-- 获取战斗期的子状态，1=备战 2=战斗中 0=当前不是战斗期
function narrowBattleVoApi:getBattleSubStatus()
    local status = self:getStatus()
    if status > 10 then
         return status % 10
    end
    return 0
end

-- 军团内邀请玩家
function narrowBattleVoApi:chatInviteUser()
    if self:getStatus() ~= 1 then
        G_showTipsDialog(getlocal("narrowBattle_operatePrompt10"))
        do return end
    end
    local function sendHandler(channelType)
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime
        local message=getlocal("narrowBattle_chatInviteDesc")
        local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
        params.narrowBattleInvite = true
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        else
            local aid=playerVoApi:getPlayerAid()
            if aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
        end
        G_showTipsDialog(getlocal("ac_movgazh1_sendSuccess"))
        self.lastInviteTime = base.serverTime
    end
    if self.lastInviteTime and (base.serverTime-self.lastInviteTime)<60 then
        G_showTipsDialog(getlocal("unionDrill_invitePrompt",{60-(base.serverTime-self.lastInviteTime)}))
    elseif allianceVoApi:isHasAlliance()==true then
        sendHandler(3)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4005"),28)
    end
end

-- 获取当前是战斗期第几轮
function narrowBattleVoApi:getCurTurnIdx()
    local turn = 0
    local status = self:getStatus()
    if status > 10 then
        turn = math.floor(status / 10)
    end
    return turn
end

-- 获取本轮对手信息
function narrowBattleVoApi:getCurTurnEnemyInfo()
    if self:checkIsBye() == true then
        return nil
    end
    local turn = self:getCurTurnIdx()
    local list = self:getRoundInfo()
    if list then
        local num = #list
        local cfg = self:getCfg("marchIndex"..num)
        if cfg and cfg[turn] then
            for k, v in pairs(cfg[turn]) do
                local lData = list[v[1]] -- 左侧军团数据
                local rData = list[v[2]] -- 右侧军团数据
                if G_checkIsSameNumber(lData[1], base.curZoneID) and G_checkIsSameNumber(lData[2], playerVoApi:getPlayerAid()) then
                    return rData
                elseif G_checkIsSameNumber(rData[1], base.curZoneID) and G_checkIsSameNumber(rData[2], playerVoApi:getPlayerAid()) then
                    return lData
                end
            end
        end
    end
    return {}
end

-- 管理员操作换线路，给新产生的替补大哥发送一条私聊，告诉他成替补了
function narrowBattleVoApi:sendChatToBeyondPartner(uid,username)
    local params=playerVoApi:getPlayerDataForChatMsg(2,1,getlocal("narrowBattle_beyondChatMessage"))
    chatVoApi:sendChatMessage(0,playerVoApi:getUid(),playerVoApi:getPlayerName(),uid,username,params)
end

-- 是否为最后一轮战斗中，此时赛季结束，新星星数产生
function narrowBattleVoApi:checkIsTheLastFightting()
    if self:getCurTurnIdx() == #self:getCfg("marchIndex6") and self:getBattleSubStatus() == 2 then
        return true
    end
    return false
end

function narrowBattleVoApi:checkHasReplayData(turn,idx)
    local playData = self:getReportPlayData(turn,idx)
    if playData == nil then
        return false
    end
    if SizeOfTable(playData) <= 0 then
        return false
    end
    for k, v in pairs(playData) do
        if SizeOfTable(v) > 0 then
            return true
        end
    end
    return false
end