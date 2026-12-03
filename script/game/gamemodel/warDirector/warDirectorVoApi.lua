require "luascript/script/config/gameconfig/warDirectorCfg"

-- 战争指挥部
warDirectorVoApi=
{	
	initTime = 0, -- 初始化时间戳
	
    buildLevel = 0, -- 建筑等级
	skillList = {}, -- 技能列表
    bagList = {}, -- 仓库
    weekStar = {}, -- 每周一星数据
    taskList = {}, -- 任务列表
    equipSkill = {}, -- 当前装备的技能

    challengeTimes = 0, -- 当日试炼挑战次数
    formationList = {}, -- 挑战阵容列表
    cTaskReward = {0,0}, -- 试炼任务奖励领取状态
    challengeBuyTims = 0, -- 购买试炼次数
    challengeScore = 0, -- 试炼积分
    challengeOcean = {}, -- 海域地形 第一位是我方  第二位是敌方
    challengeResetTime = 0, -- 试炼刷新时间
    challengeRecordList = {}, -- 挑战记录列表
    challengeRecordBattle = {}, -- 挑战记录战斗
    challengeTaskReward = {}, -- 挑战次数奖励领取标识
    challengeDifficult = 4, -- 试炼关卡最高等级，4为S级
    challengeEnemyTroopNum = {}, -- 挑战次数奖励领取标识

    aPointTotal = 0, -- 军团成员总积分
    aPointRewardFlag = {}, -- 军团积分奖励领取标识
    memberPointRank = {}, -- 军团成员积分排名列表
    aPointHasRewardNum = {}, -- 军团积分奖励已经领取多少

    weekTime = 0, -- 每周一星刷新
}

-- 清理数据
function warDirectorVoApi:clear()
	
	self.initTime = 0 -- 初始化时间戳
    
    self.buildLevel = 0 -- 建筑等级
    self.skillList = {} -- 技能列表
    self.bagList = {} -- 仓库
    self.weekStar = {} -- 每周一星数据
    self.taskList = {} -- 任务列表
    self.equipSkill = {} -- 当前装备的技能

    self.challengeTimes = 0 -- 当日试炼挑战次数
    self.formationList = {} -- 挑战阵容列表
    self.cTaskReward = {0,0} -- 试炼任务奖励领取状态
    self.challengeBuyTims = 0 -- 购买试炼次数
    self.challengeScore = 0 -- 试炼积分
    self.challengeOcean = {} -- 海域地形 第一位是我方  第二位是敌方
    self.challengeResetTime = 0 -- 试炼刷新时间
    self.challengeRecordList = {} -- 挑战记录列表
    self.challengeRecordBattle = {} -- 挑战记录战斗
    self.challengeTaskReward = {} -- 挑战次数奖励领取标识
    self.challengeDifficult = 4
    self.challengeEnemyTroopNum = {}

    self.aPointTotal = 0 -- 军团成员总积分
    self.aPointRewardFlag = {} -- 军团积分奖励领取标识
    self.memberPointRank = {} -- 军团成员积分排名列表
    self.aPointHasRewardNum = {}

    self.weekTime = 0 -- 每周一星刷新
end

function warDirectorVoApi:initData(initData)

    -- 个人数据
    local data = initData.user
    if data then

        self.initTime = base.serverTime

        if data.level then
            self.buildLevel = data.level
        end

        if data.skills then
            self.skillList = data.skills
        end

        if data.week_at then
            self.weekTime = data.week_at
        end

        if data.bag then
            self.bagList = data.bag
        end

        if data.weektk then
            self.weekStar = data.weektk
        end

        if data.task then
            self.taskList = data.task
        end
        
        if data.usedSkills then
            self.equipSkill = data.usedSkills
        end
        if data.challengenum then
            self.challengeTimes = data.challengenum
        end
    end

    local cData = initData.warChallenge
    if cData then
        if cData.formation then
            self.formationList = cData.formation
        end
        if cData.cinfo and cData.cinfo.reward then
            self.challengeTaskReward = cData.cinfo.reward
        end
        if cData.score then
            self.challengeScore = cData.score
        end
        if cData.buynum then
            self.challengeBuyTims = cData.buynum
        end
        if cData.oceans then
            self.challengeOcean = cData.oceans
        end
        if cData.day_at then
            self.challengeResetTime = cData.day_at
        end
        if cData.alliancePoint then
            self.aPointTotal = cData.alliancePoint
        end
        if cData.alliancerd then
            self.aPointRewardFlag = cData.alliancerd
        end
        if cData.memberRank then
            self.memberPointRank = cData.memberRank
        end
        if cData.diff then
            self.challengeDifficult = cData.diff
        end
        if cData.alliancerds then
            self.aPointHasRewardNum = cData.alliancerds
        end
        if cData.troopNum then
            self.challengeEnemyTroopNum = cData.troopNum
        end
    end
end

function warDirectorVoApi:getWarDirectorRequest(callback)
    local cmd="wardirector.main.init"
    local params={}
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    return cmd,params,onRequestEnd
end

-- 请求初始化数据
function warDirectorVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warDirectorInit(requestCallBack)
end

-- 试炼挑战 初始化
function warDirectorVoApi:requestInitChallengeData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:warDirectorChanglleInit(requestCallBack)
end

-- 请求挑战记录列表
function warDirectorVoApi:requestChallengeRecordList(callBack)
    local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/wardirector/battlelog/get"
    local reqTb = {zid=base.curZoneID,uid=playerVoApi:getUid()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            self.challengeRecordList = retData.data.report
            if callBack then
                callBack()
            end
        end
    end
end

-- 请求挑战记录战斗
function warDirectorVoApi:requestChallengeRecordBattle(callBack,id)
    if self.challengeRecordBattle and self.challengeRecordBattle[tostring(id)]==nil then
        local httpUrl="http://"..base.serverIp.."/tank-server/public/index.php/wardirector/battlelog/replay"
        local reqTb = {id=id,zid=base.curZoneID,uid=playerVoApi:getUid()}
        local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
        print("retStr",retStr)
        if(retStr~="")then
            local retData=G_Json.decode(retStr)
            if retData and retData.ret==0 then
                self.challengeRecordBattle[tostring(id)] = retData.data.report
                if callBack then
                    callBack()
                end
            end
        end
    else
        if callBack then
            callBack()
        end
    end
end

-- 主面板
function warDirectorVoApi:showMainDialog(layerNum, tabIdx)
    if base.warDirectorSwitch~=1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),28)
        do return end
    end
    if playerVoApi:getPlayerLevel()<self:getOpenLevel() then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("warDirect_title"),self:getOpenLevel()}),28)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getOpenLevel()}),30)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warDirector/warDirectorDialog"
        local td=warDirectorDialog:new(tabIdx)
        local tabStr = {getlocal("warDirect_tab1"),getlocal("warDirect_tab2"),getlocal("warDirect_tab3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("warDirect_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    warDirectorVoApi:requestInitData(showDialog)
end

-- 试炼挑战
function warDirectorVoApi:showChallengeDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warDirector/warDirectorChallengeDialog"
        local td=warDirectorChallengeDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("warDirect_challenge"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitChallengeData(showDialog)
end

-- 每日任务
function warDirectorVoApi:showDailyTaskDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warDirector/warDirectorDailyTaskDialog"
        local td=warDirectorDailyTaskDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_ganenjiehuikui_eveTask"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

function warDirectorVoApi:showSetTroopDialog(layerNum,idx)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warDirector/warDirectorSetTroopDialog"
        local td=warDirectorSetTroopDialog:new(idx)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetCard"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

function warDirectorVoApi:showRecordDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/warDirector/warDirectorRecordDialog"
        local td=warDirectorRecordDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("warDirect_challengeRecord"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestChallengeRecordList(showDialog)
end

-- 升级小面板
function warDirectorVoApi:showUpgradeSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/warDirector/warDirectorUpgradeSD"
    local td=warDirectorUpgradeSD:new()
    td:init(layerNum,parent,callBack)
end

-- 军团奖励
function warDirectorVoApi:showAllianceRewardSmallDialog(layerNum,parent,callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            require "luascript/script/game/scene/gamedialog/warDirector/warDirectorChallengeRewardSD"
            local td=warDirectorChallengeRewardSD:new()
            td:init(layerNum,parent,callBack)
        end
    end
    socketHelper:warDirectorMemberPointRank(requestCallBack)
end

-- 查看挑战阵容
function warDirectorVoApi:showChallengeTroopInfoSmallDialog(layerNum,parent,idx,closeCallBack)
    require "luascript/script/game/scene/gamedialog/warDirector/warDirectorChallengeTroopSD"
    local td=warDirectorChallengeTroopSD:new()
    td:init(layerNum,parent,idx,closeCallBack)
end

-- 技能信息小面板
function warDirectorVoApi:showSkillInfoSmallDialog(layerNum,parent,callBack,skillKey)
    require "luascript/script/game/scene/gamedialog/warDirector/warDirectorSkillInfoSD"
    local td=warDirectorSkillInfoSD:new()
    td:init(layerNum,parent,callBack,skillKey)
end

-- 技能修理小面板
function warDirectorVoApi:showSkillRepairSmallDialog(layerNum,parent,callBack,skillKey)
    require "luascript/script/game/scene/gamedialog/warDirector/warDirectorSkillRepairSD"
    local td=warDirectorSkillRepairSD:new()
    td:init(layerNum,parent,callBack,skillKey)
end

-- 道具信息小面板
function warDirectorVoApi:showSkillPropInfoSmallDialog(layerNum,item)
    require "luascript/script/game/scene/gamedialog/warDirector/warDirectorPropInfoSD"
    local td=warDirectorPropInfoSD:new()
    td:init(layerNum,item)
end

function warDirectorVoApi:getOpenLevel()
    return warDirectorCfg.main.unlocklevel
end

function warDirectorVoApi:isOpen()
    if base.warDirectorSwitch==1 and playerVoApi:getPlayerLevel()>=self:getOpenLevel() then
        return true
    else
        return false
    end
end

function warDirectorVoApi:checkInit()
    if self.initTime==0 then
        return false
    else
        return true
    end
end

function warDirectorVoApi:getBuildLevel()
	return self.buildLevel
end

function warDirectorVoApi:checkBuildLevelMax()
    if self.buildLevel>=warDirectorCfg.main.maxLevel then
        return true
    else
        return false
    end
end

function warDirectorVoApi:getBuildCfg(lv)
    local level = nil
    if lv==nil then
        level = self:getBuildLevel()
    else
        level = lv
    end
    return warDirectorCfg.building[level]
end

function warDirectorVoApi:getSystemAddAtt(lv,noSort)
    local attUp = {}
    local cfg = self:getBuildCfg(lv)
    if cfg then
        attUp = boatSkinVoApi:formatAtt(cfg)
        if noSort~=true then
            attUp = superEquipVoApi:getEquipAttUpForShow(attUp)
        end
    end
    return attUp
end

function warDirectorVoApi:checkSystemUnlock(noTips)
	if self:getBuildLevel()<=0 then
		if noTips~=true then
	        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_unlockPrompt"),28)
		end
        return false
    else
    	return true
    end
end

function warDirectorVoApi:getMyChallengeLevel()
    local playerLevel = playerVoApi:getPlayerLevel()
    local lv = 0
    for k,v in pairs(warDirectorCfg.main.levelNeed) do
        if playerLevel>=v then
            lv = k
        end
    end
    return lv,(lv==#warDirectorCfg.main.levelNeed)
end

function warDirectorVoApi:getChallengeList()
    local lv = self:getMyChallengeLevel()
    return warDirectorCfg.fight[lv] or {}
end

function warDirectorVoApi:getChallengeLvStr()
    local lv = self:getMyChallengeLevel()
    local plv1 = warDirectorCfg.main.levelNeed[lv]
    local plv2 = warDirectorCfg.main.levelNeed[lv+1]
    local str = getlocal("ac_vipkh_shop"..lv).."："..G_LV()..plv1
    if plv2 then
        str = str.."~"..G_LV()..plv2
    else
        str = str.."+"
    end
    return str
end

function warDirectorVoApi:getChallengeTimes()
    return self.challengeTimes
end

function warDirectorVoApi:getLeftChallengeTimes()
    local num = 0
    num = math.max(num,self:getChallengeMaxTimes()-self:getChallengeTimes())
    return num
end

function warDirectorVoApi:getChallengeBuyTimes()
    return self.challengeBuyTims
end

function warDirectorVoApi:getChallengeBuyTimesMax()
    return warDirectorCfg.main.buyChallenge
end

function warDirectorVoApi:checkCanBuyChallengeTimes()
    if self:getChallengeBuyTimes()>=self:getChallengeBuyTimesMax() then
        return false
    else
        return true
    end
end

function warDirectorVoApi:getChallengeBuyTimesCost()
    local times = self:getChallengeBuyTimes()
    local len = #warDirectorCfg.main.buyPrice
    local num = times+1
    if num>len then
        num = len
    end
    return warDirectorCfg.main.buyPrice[num]
end

function warDirectorVoApi:getChallengeMaxTimes()
    -- b88 增加试炼挑战次数
    local num = G_addBuff("b88") or 0
    return warDirectorCfg.main.freeChallenge + self:getChallengeBuyTimes() + num
end

function warDirectorVoApi:getFormKeyByIdx(idx)
    return self.formationList[idx]
end

function warDirectorVoApi:getChallengeFormCfg(idx)
    local formKey = self:getFormKeyByIdx(idx)
    local cfg = warDirectorCfg.formList[formKey]
    return cfg
end

function warDirectorVoApi:getFormTroopFirstFleetKey(idx)
    local cfg = self:getChallengeFormCfg(idx)
    if cfg.troops then
        return cfg.troops[1]
    end
end

function warDirectorVoApi:getChallengeCfg(idx)
    local level = self:getMyChallengeLevel()
    local cfg = warDirectorCfg.fight[level][idx]
    return cfg
end

-- 试炼军团积分
function warDirectorVoApi:getChallengeAPoint()
    return self.aPointTotal
end

-- 试炼个人积分
function warDirectorVoApi:getChallengePoint()
    return self.challengeScore
end

-- 检测是否跨天
function warDirectorVoApi:checkIsToday()
    return G_isToday(self.initTime)
end

-- 获取试炼挑战的阵容
function warDirectorVoApi:getChallengeTroopData(idx)
    local cfg = self:getChallengeFormCfg(idx)
    local troops = {{},{},{},{},{},{}}
    local heroList = {}
    if cfg then
        if cfg.troops then
            for k,v in pairs(cfg.troops) do
                troops[k] = {}
                troops[k][1] = tonumber(RemoveFirstChar(v))
                troops[k][2] = (self.challengeEnemyTroopNum[idx]<=0 and 3000 or self.challengeEnemyTroopNum[idx])
            end
        end
        local fightCfg = self:getChallengeCfg(idx)
        if cfg.hero and fightCfg then
            for k,v in pairs(cfg.hero) do
                heroList[v] = {fightCfg.heroLv,fightCfg.color[k]}
            end
        end
    end
    return {troops=troops,hero=cfg.hero,heroList=heroList}
end

-- 获取试炼挑战的带兵量
function warDirectorVoApi:getChallengeTroopNum()
    local lv = self:getMyChallengeLevel()
    return warDirectorCfg.main.forceAdd[lv]
end

-- 获取技能列表
function warDirectorVoApi:getSkillList()
    return self.skillList
end

-- 获取技能配置
function warDirectorVoApi:getSkillCfg(skillKey)
    return warDirectorCfg.skill[skillKey]
end

-- 获取技能名称
function warDirectorVoApi:getSkillName(skillKey)
    return getlocal("warDirect_skillName_"..skillKey)
end

-- 获取技能等级
function warDirectorVoApi:getSkillLevel(skillKey)
    local level = 1
    local skill = self:getSkillData(skillKey)
    if skill and skill[1] then
        level = skill[1]
    end
    return level
end

-- 获取技能的耐久度
function warDirectorVoApi:getSkillDurable(skillKey)
    local dur = self:getSkillDurableValue(skillKey)
    local max = self:getSkillMaxDurableValue()
    return string.format("%0.2f",dur/max*100),dur
end

function warDirectorVoApi:checkSkillCanRepair(skillKey)
    local dur = self:getSkillDurableValue(skillKey)
    local max = self:getSkillMaxDurableValue()
    if dur>=max then
        return false
    else
        return true
    end
end

-- 获取技能的耐久值与最大耐久值
function warDirectorVoApi:getSkillDurableValue(skillKey)
    local skillData = self:getSkillData(skillKey)
    local dur = 0
    if skillData and skillData[2] then
        dur = skillData[2]
    end
    return dur
end

function warDirectorVoApi:getSkillMaxDurableValue()
    local lv = self:getBuildLevel()
    local max = warDirectorCfg.main.baseEND + math.floor(lv/5)*warDirectorCfg.main.addEND
    return max
end

function warDirectorVoApi:getEquipSkillList()
    return self.equipSkill
end

-- 获取当前装配的技能强度综合
function warDirectorVoApi:getEquipSkillPower()
    local power = 0
    for k,v in pairs(self:getEquipSkillList()) do
        power = power + self:getSkillPower(v)
    end
    return power
end

-- 获取本周充值钻石数
function warDirectorVoApi:getWeekRecharge()
    return self.weekStar[1] or 0
end

-- 获取本周领取一星奖励次数
function warDirectorVoApi:getWeekRewardTimes()
    return self.weekStar[2] or 0
end

-- 获取每周一星奖励重置倒计时
function warDirectorVoApi:getWeekResetLeftTime()
    if self.weekTime>0 then
        return G_getWeeTs(self.weekTime+3600*24*7.5)-base.serverTime
    else
        return G_getWeeTs(self.initTime+3600*24*7.5)-base.serverTime
    end
end

function warDirectorVoApi:checkWeekNeedReset()
    if self:getWeekResetLeftTime()<=0 then
        return true
    else
        return false
    end
end

-- 获取仓库列表
function warDirectorVoApi:getBagList()
    return self.bagList
end

-- 获取仓库内道具数量
function warDirectorVoApi:getPropNumFromBag(key)
    return self.bagList[key] or 0
end

-- 获取任务配置
function warDirectorVoApi:getTaskCfg(key)
    return warDirectorCfg.task[key]
end

-- 获取任务列表(原生数据)
function warDirectorVoApi:getTaskList()
    return self.taskList
end

-- 获取任务领取状态
function warDirectorVoApi:getTaskRewardFlag(taskKey)
    local bRet = 0
    if self.taskList and self.taskList[taskKey] then
        bRet = self.taskList[taskKey][2] or 0
    end
    return bRet
end

-- 获取每日任务奖励
function warDirectorVoApi:getTaskReward(taskKey)
    local taskCfg = self:getTaskCfg(taskKey)
    return taskCfg.gift
end

-- 获取任务名称
function warDirectorVoApi:getTaskNameStr(taskKey)
    local taskCfg = self:getTaskCfg(taskKey)
    return getlocal("warDirect_dailyTaskName_"..taskCfg.type,{FormatNumber(taskCfg.num)})
end

-- 获取任务进度
function warDirectorVoApi:getTaskSchedule(taskKey)
    local completeNum,needNum = 0,0
    local taskVo = self:getTaskList()[taskKey]
    if taskVo then
        local cfg = self:getTaskCfg(taskKey)
        needNum = cfg.num
        completeNum = taskVo[1]
    end
    return completeNum,needNum
end

-- 获取今日任务完成次数与最大任务数
-- group: 1=个人 2=军团
function warDirectorVoApi:getTaskCompleteAndMax(group)
    local completeNum,maxNum = 0,0
    for k,v in pairs(self:getTaskList()) do
        local cfg = self:getTaskCfg(k)
        if group==nil or cfg.group==group then
            maxNum = maxNum + 1
            if cfg and v[1]>=cfg.num then
                completeNum = completeNum + 1
            end
        end
    end
    return completeNum,maxNum
end

function warDirectorVoApi:getSkillData(skillKey)
    return self:getSkillList()[skillKey]
end

-- 获得技能当前能升的最高等级（受建筑影响）
function warDirectorVoApi:getSkillMaxLevelByBuild()
    local buildCfg = self:getBuildCfg()
    return buildCfg.maxSkill
end

-- 获得技能突破当前等级限制的next建筑等级
function warDirectorVoApi:getSkillLevelUnlock()
    local buildCfg = self:getBuildCfg()
    local lv = self:getBuildLevel()
    for k=lv,warDirectorCfg.main.maxLevel do
        local cfg = warDirectorCfg.building[k]
        if cfg and cfg.maxSkill>buildCfg.maxSkill then
            lv = k
            do break end
        end
    end
    return lv
end

-- 获取技能理论最高等级，（建筑100级的时候）
function warDirectorVoApi:getSkillMaxLevel()
    return warDirectorCfg.building[warDirectorCfg.main.maxLevel].maxSkill
end

function warDirectorVoApi:getSkillEquipIdx(skillKey)
    for k,v in pairs(self:getEquipSkillList()) do
        if v==skillKey then
            do return k end
        end
    end
end

function warDirectorVoApi:getSkillPower(skillKey,level)
    local lv = level or self:getSkillLevel(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local power = 0
    if cfg and cfg.strength and cfg.strength[lv] then
        power = cfg.strength[lv]
    end
    return power
end

function warDirectorVoApi:getSkillDescStr(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local skillLv = self:getSkillLevel(skillKey)
    local partStr1 = cfg.checkTarget==nil and "" or getlocal("warDirect_skillDesc_partA"..cfg.checkTarget)
    local partStr2 = cfg.firstState==nil and "" or getlocal("warDirect_skillDesc_partB"..cfg.firstState)
    local partStr3 = cfg.checkShip==nil and "" or getlocal("alienArms_ship_name"..cfg.checkShip)
    local partStr4 = cfg.sltNum
    local partStr5 = cfg.shipTypeNum
    local partStr6 = cfg.toTarget==nil and "" or getlocal("warDirect_skillDesc_partA"..cfg.toTarget)
    local partStr7 = nil
    if cfg.effectLocation then
        for k,v in pairs(cfg.effectLocation) do
            if partStr7==nil then
                partStr7 = ""..v
            else
                partStr7 = partStr7..","..v
            end
        end
    end
    local partStr8 = cfg.upOrDown==nil and "" or getlocal("warDirect_skillDesc_partC"..cfg.upOrDown)
    local partStr9 = cfg.effectShip==nil and "" or getlocal("alienArms_ship_name"..cfg.effectShip)
    local partStr10 = cfg.turn
    local partStr11 = G_getBuffNameById(cfg.attType[1])
    local partStr12 = cfg.attType[1]==nil and "" or redEquipVoApi:getEffectValueStr(G_getBuffKeyById(cfg.attType[1]),cfg.value[1][skillLv],true,true)
    local partStr13 = G_getBuffNameById(cfg.attType[2])
    local partStr14 = cfg.attType[2]==nil and "" or redEquipVoApi:getEffectValueStr(G_getBuffKeyById(cfg.attType[2]),cfg.value[2][skillLv],true,true)
    local partStr15 = G_getBuffNameById(cfg.attType[3])
    local partStr16 = cfg.attType[3]==nil and "" or redEquipVoApi:getEffectValueStr(G_getBuffKeyById(cfg.attType[3]),cfg.value[3][skillLv],true,true)
    return getlocal("warDirect_skillDesc_type"..cfg.descType,{partStr1,partStr2,partStr3,partStr4,partStr5,partStr6,partStr7,partStr8,partStr9,partStr10,partStr11,partStr12,partStr13,partStr14,partStr15,partStr16})
end

-- 获取技能解锁条件
function warDirectorVoApi:getSkillUnlock(skillKey)
    return self:getSkillCfg(skillKey)["levelNeed"]
end

-- 获取技能状态
-- 0=未解锁 1=可升级 2=达到当前上限 3=已满级
function warDirectorVoApi:getSkillStatus(skillKey)
    local status = 0 
    if self:getSkillData(skillKey)~=nil then
        status = 1
        local skillLv = self:getSkillLevel(skillKey)
        if skillLv>=self:getSkillMaxLevel() then
            return 3
        elseif skillLv>=self:getSkillMaxLevelByBuild() then
            return 2
        end
    end
    return status
end

function warDirectorVoApi:getskillAddAtt(skillKey,level,noSort)
    local attUp = {}
    local lv = nil
    if level then
        lv = level
    else
        lv = self:getSkillLevel(skillKey)
    end
    local cfg = self:getSkillCfg(skillKey)
    if cfg then
        for k,v in pairs(cfg.attType) do
            local buffKey = G_getBuffKeyById(v)
            if buffKey then
                attUp[buffKey] = cfg.value[k][level]
            end
        end
        if noSort~=true then
            attUp = superEquipVoApi:getEquipAttUpForShow(attUp)
        end
    end
    return attUp
end

function warDirectorVoApi:getSkillLevelUpCost(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local lv = self:getSkillLevel(skillKey)
    local tb = {}
    tb.wardirect = cfg.lvCost[lv]
    return tb
end

function warDirectorVoApi:getRepairNeed(skillKey,durable)

    local repairValue = 0
    if skillKey then
        repairValue = durable 
    else
        local skillList = self:getEquipSkillList()
        local maxDurable = self:getSkillMaxDurableValue()
        for k,v in pairs(skillList) do
            if v~="" then
                repairValue = repairValue + (maxDurable-self:getSkillDurableValue(v))
            end
        end
    end
    local needPropNum = math.ceil(repairValue/warDirectorCfg.main.fixEND)
    local hasPropNum = self:getPropNumFromBag(warDirectorCfg.main.fixItem)
    local needGems = 0
    local costPropNum = math.min(needPropNum,hasPropNum)
    if costPropNum<needPropNum then
        needGems = (needPropNum-costPropNum)*warDirectorCfg.main.fixPrice
    end
    print("getRepairNeed",needPropNum,hasPropNum,costPropNum,needGems,repairValue)
    return costPropNum,needGems,needPropNum
end

-- 获取军团成员排名列表
function warDirectorVoApi:getMemberPointRank()
    return self.memberPointRank 
end

function warDirectorVoApi:getSkillKeyByEquipIdx(idx)
    local tb = warDirectorVoApi:getEquipSkillList()
    if tb then
        return tb[idx]
    end
end

function warDirectorVoApi:getSkillPicName(skillKey)
    return "warDirect_skillIcon_"..skillKey..".png"
end

function warDirectorVoApi:getSkillFragmentName(key)
    local skillKey = "j"..RemoveFirstChar(key)
    local skillName = self:getSkillName(skillKey)
    return skillName..G_getLS(""," ")..getlocal("fragment")
end

function warDirectorVoApi:getSkillFragmentDesc(key)
    local skillKey = "j"..RemoveFirstChar(key)
    local skillName = self:getSkillName(skillKey)
    return getlocal("warDirect_skillDesc_f",{skillName})
end

function warDirectorVoApi:getFragmentDecomposeGet(key,num)
    local getNum = warDirectorCfg.main.itemDecompose[key]
    local bRet = {}
    if getNum then
        bRet.wardirect = {}
        bRet.wardirect[warDirectorCfg.main.fixItem] = getNum*num
    end
    return bRet
end

function warDirectorVoApi:getAPointRewardFlag(idx)
    return self.aPointRewardFlag[idx] or 0
end

function warDirectorVoApi:getChallengeOcean()
    return self.challengeOcean
end

function warDirectorVoApi:getChallengeRecordList()
    return self.challengeRecordList
end

function warDirectorVoApi:playRecordBattleData(id)
    local data = self.challengeRecordBattle[tostring(id)]
    if data then
        local battleData={}
        battleData.data={}
        battleData.data.report=data
        battleData.battleType = G_warDirector_battleType
        battleData.isReport = true 
        battleScene:initData(battleData)
    end
end

function warDirectorVoApi:getChallengeTimesRewardFlag(rid)
    return self.challengeTaskReward[rid] or 0
end

function warDirectorVoApi:getChallengeDifficult(diff)
    local bRet = diff
    if bRet>3 then
        local cLv,isMax = warDirectorVoApi:getMyChallengeLevel()
        if isMax==true then
            bRet = self.challengeDifficult
        end
    end
    return bRet
end

function warDirectorVoApi:checkSkillEquipPosUnlock(idx)
    local needLv = warDirectorCfg.main.placeUnlock[idx] or warDirectorCfg.main.placeUnlock[#warDirectorCfg.main.placeUnlock]
    if self:getBuildLevel()>=needLv then
        return true
    else
        return false,needLv
    end
end

function warDirectorVoApi:dailyTaskGoTo(taskKey)
    local cfg = self:getTaskCfg(taskKey)
    G_taskGoToDialog(cfg.type)
end

-- 有没有可用的技能槽
function warDirectorVoApi:checkHasCanEquipPos()
    for k,v in pairs(self:getEquipSkillList()) do
        if self:checkSkillEquipPosUnlock(k)==true and v=="" then
            return true
        end
    end
    return false
end

function warDirectorVoApi:gotoDialogForCue(cuiId,layerNum)
    warDirectorVoApi:showMainDialog(layerNum)
end

-- 是否建筑材料足够可以升级
function warDirectorVoApi:checkBuildCanUpgrade()
    if self:checkBuildLevelMax()==true then
        do return false end
    end
    local cfg = self:getBuildCfg(self:getBuildLevel()+1)
    local costTb = FormatItem(cfg.cost)
    for k,v in pairs(costTb) do
        if self:getPropNumFromBag(v.key)<v.num then
            do return false end
        end
    end
    do return true end
end

-- 是否技能材料足够可以升级
function warDirectorVoApi:checkHasSkillCanLevelUp()
    local list = self:getSkillList()
    for k,v in pairs(list) do
        if v[1]<self:getSkillMaxLevelByBuild() then
            local cost = self:getSkillLevelUpCost(k)
            cost = FormatItem(cost)
            local canLevelUp = true
            for kk,vv in pairs(cost) do
                if self:getPropNumFromBag(vv.key)<vv.num then
                    canLevelUp = false
                end
            end
            if canLevelUp==true then
                return true
            end
        end
    end
    do return false end
end

-- 是否有技能需要修理
function warDirectorVoApi:checkHasSkillNeedRepair()
    local list = self:getEquipSkillList()
    for k,v in pairs(list) do
        if v and v ~= "" and self:checkSkillNeedRepair(v)==true then
            do return true end
        end
    end
    do return false end
end

function warDirectorVoApi:checkWeekStarCanReward()
    local canRewardTime = math.floor(self:getWeekRecharge()/warDirectorCfg.main.rechargeNum)
    if canRewardTime>self:getWeekRewardTimes() then
        return true
    else
        return false
    end
end

function warDirectorVoApi:checkSkillNeedRepair(skillKey)
    local dur = self:getSkillDurableValue(skillKey)
    if dur<warDirectorCfg.main.alarmEND then
        return true
    else
        return false
    end
end

function warDirectorVoApi:getBuildUnlockSkillLevel()
    local bRet = {getlocal("warDirect_buildUnlockSkill1")}
    local lvStart = nil
    local lvEnd = nil
    local unlock = nil 
    local num = 1
    local len = #warDirectorCfg.building
    for k,v in pairs(warDirectorCfg.building) do
        if lvStart==nil then
            lvStart = k
            unlock = v.maxSkill
        else
            if v.maxSkill==unlock then
                lvEnd = k
            else
                table.insert(bRet,num.."."..getlocal("warDirect_buildUnlockSkill2",{lvStart.."~"..lvEnd,unlock}))
                lvStart = k
                lvEnd = k
                unlock = v.maxSkill
                num = num + 1

                if k==len then
                    table.insert(bRet,num.."."..getlocal("warDirect_buildUnlockSkill2",{lvStart,unlock}))
                end
            end
        end
    end
    return bRet
end

function warDirectorVoApi:checkBuildUnlock()
    if self:isOpen()==true then
        if self:getBuildLevel()>0 then
            return true
        end
    end
    do return false end
end

function warDirectorVoApi:getaPointRewardLeftAndMax(idx)
    return (warDirectorCfg.main.giftLimit-(self.aPointHasRewardNum[idx] or 0)),warDirectorCfg.main.giftLimit
end

-- 每日任务是否有可以领奖的
function warDirectorVoApi:checkDailyTaskCanReward()
    local taskList = self:getTaskList()
    for k,v in pairs(taskList) do
        local completeNum,needNum = self:getTaskSchedule(k)
        if completeNum>=needNum and v[2]~=1 then
            return true
        end
    end
    return false
end

-- 战报里面，计算技能总江都
function warDirectorVoApi:getReportWarSkillPower(list)
    local power = 0
    for k,v in pairs(list) do
        power = power + warDirectorVoApi:getSkillPower(k,v)
    end
    return power
end

