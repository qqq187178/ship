require "luascript/script/config/gameconfig/mechaCfg"
require "luascript/script/game/gamemodel/mecha/mechaVo"
require "luascript/script/game/gamemodel/mecha/mechaCardVo"
require "luascript/script/game/gamemodel/mecha/mechaTroopsVoApi"

-- 灭世机甲 api
mechaVoApi=
{   
    initTime = nil, -- 是否初始化
    mechaList = nil, -- 所有机甲
    mechaNum = 0, -- 拥有的机甲数量
    mechaStatus = {}, -- 机甲出征数据
    cardList = {}, -- 所有芯片
    cardNum = 0, -- 拥有芯片总数量
    cpuPosCardList = nil, -- 按核心和号位分类的所有芯片
    planList = {}, -- 方案数据
    storeList = {}, -- 仓库数据
    controlList = {}, -- 控制室数据
    cardPlanList = nil, -- 芯片装备方案列表 { ["l86"]=2 ... }
    mechaSkillList = nil, -- 机甲装备的技能列表
}

-- 清理数据
function mechaVoApi:clear()
    self.initTime = nil
    self.mechaList = nil
    self.mechaNum = 0
    self.mechaStatus = {}
    self.cardList = {}
    self.cardNum = 0
    self.cpuPosCardList = nil
    self.planList = {}
    self.storeList = {}
    self.controlList = {}
    self.cardPlanList = nil
    self.mechaSkillList = nil
end

function mechaVoApi:initData(data)

    if data then

        if data.info then
            self:initMechaList(data.info)
        end

        if data.scheme then
            self.planList = data.scheme
            self:initCardPlanList()
        end

        if data.chip then
            self:initCardList(data.chip)
        end        

        if data.mstore then
            self.storeList = data.mstore
        end

        if data.stats then
            self.mechaStatus = data.stats
        end

        if data.control then
            self.controlList = data.control
        end

        if data.showid then
            self.showMechaId = data.showid
        end

        if data.mskill then
            self.mechaSkillList = data.mskill
        end

        if data.stats then
            mechaTroopsVoApi:setStats(data.stats)
        end

        if data.program then -- 程式
            self.program = data.program
        end
    end
end

-- 请求初始化数据
function mechaVoApi:requestInitData(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.initTime = base.serverTime
        end
        if callBack then
            callBack()
        end
    end
    if flag == true or self.initTime == nil then
        socketHelper:mechaInit(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

function mechaVoApi:requestEquipCpu(callBack,planId,cpuId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaEquipCpu(requestCallBack,planId,cpuId)
end

function mechaVoApi:requestPlanOperate(callBack,option,scid,mid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaPlanOperate(requestCallBack,option,scid,mid)
end

function mechaVoApi:requestControlUp(callBack,cid,res)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaControlUp(requestCallBack,cid,res)
end

function mechaVoApi:requestPartUp(callBack,mid,mp,study)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("tender_upgrade_success"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaPartUp(requestCallBack,mid,mp,study)
end

function mechaVoApi:requestPartGrade(callBack,mid,mp)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("superEquip_advance_success"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaPartGrade(requestCallBack,mid,mp)
end

function mechaVoApi:requestPartSkillReset(callBack,mid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("expeditionRestartSuccess"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaPartSkillReset(requestCallBack,mid)
end

function mechaVoApi:requestPartSkillSelect(callBack,mid,mp,sid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("ac_jzpy_selectSucceed"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:mechaPartSkillSelect(requestCallBack,mid,mp,sid)
end

-- 机甲欢迎界面
function mechaVoApi:showHelloDialog(layerNum)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("mecha_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaHelloDialog"
        local td=mechaHelloDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

-- 机甲主界面
function mechaVoApi:showMainDialog(layerNum,needRequest)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("unionDrill_title"),self:getOpenLv()}),28)
        do return end
    end

    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaMainDialog"
        local td=mechaMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog,needRequest)
end

-- 芯片
function mechaVoApi:showCpuDialog(layerNum, defaultPlanId)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaCpuDialog"
        local td=mechaCpuDialog:new(defaultPlanId)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_func_btn5"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 控制室
function mechaVoApi:showControlDialog(layerNum)
    if self:checkControlOpen() == false then
        G_showTipsDialog(getlocal("backstage180"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaControlDialog"
        local td=mechaControlDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_func_btn4"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 机甲组装
function mechaVoApi:showComposeDialog(layerNum, mechaId)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaComposeDialog"
        local td=mechaComposeDialog:new(mechaId)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_compose_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

-- 机甲升级
function mechaVoApi:showUpgradeDialog(layerNum, mechaId)
    if self:getMechaUnlockPartNum(mechaId) < self:getCfg("levelUnlock") then
        G_showTipsDialog(getlocal("mecha_upgrade_prompt1",{self:getCfg("levelUnlock")}))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaUpgradeDialog"
        local td=mechaUpgradeDialog:new(mechaId)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_upgrade_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 天赋界面
function mechaVoApi:showTalentDialog(layerNum,mechaId)
    if self:checkControlOpen() == false then
        G_showTipsDialog(getlocal("backstage180"))
        do return end
    end
    if self:getMechaUnlockPartNum(mechaId) < self:getCfg("talentUnlock") then
        G_showTipsDialog(getlocal("mecha_upgrade_prompt1",{self:getCfg("talentUnlock")}))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaTalentDialog"
        local td=mechaTalentDialog:new(mechaId)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_func_btn3"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 部位强化 首页
function mechaVoApi:showPartUpMainDialog(layerNum,mechaId)
    if self:getMechaUnlockPartNum(mechaId) < self:getCfg("partUnlock") then
        G_showTipsDialog(getlocal("mecha_upgrade_prompt1",{self:getCfg("partUnlock")}))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaPartUpMainDialog"
        local td=mechaPartUpMainDialog:new(mechaId)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_func_btn1"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 部位强化 强化与进阶界面
function mechaVoApi:showPartUpLevelDialog(layerNum,mechaId,operateCallBack,mp)
    if self:getMechaUnlockPartNum(mechaId) < self:getCfg("partUnlock") then
        G_showTipsDialog(getlocal("mecha_upgrade_prompt1",{self:getCfg("partUnlock")}))
        do return end
    end
    if self:checkPartUnlock(mechaId, mp) == false then
        G_showTipsDialog(getlocal("mecha_partUp_prompt10"))
        do return end
    end
    if self:checkPartUpIsGrade(mechaId,mp) == true then
        G_showTipsDialog(getlocal("mecha_partUp_prompt11"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaPartUpLevelDialog"
        local td=mechaPartUpLevelDialog:new(mechaId,operateCallBack,mp)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_func_btn1"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 部位强化 选择技能界面
function mechaVoApi:showPartUpSkillDialog(layerNum,mechaId,operateCallBack)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaPartUpSkillDialog"
        local td=mechaPartUpSkillDialog:new(mechaId,operateCallBack)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mecha_partUp_skillBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 材料仓库
function mechaVoApi:showStoreSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/mecha/mechaStoreSD"
        local td = mechaStoreSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_store_title"), width = 530, height = 600}
        td:init(initData)
    end
    self:requestInitData(showDialog, true)
    -- showDialog()
end

-- 显示cpu核心的详情小面板
function mechaVoApi:showCpuCoreSD(layerNum,parent,planId,cpuId,operateCallBack)
    require "luascript/script/game/scene/gamedialog/mecha/mechaCpuCoreSD"
    local td = mechaCpuCoreSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("playerInfo"), width = 470, height = 400, planId=planId, cpuId=cpuId, operateCallBack=operateCallBack, bkg="mecha_cardInfoBg.png", bkgRect=CCRect(22, 64, 1, 1)}
    td:init(initData)
end

-- 显示cpu芯片的详情小面板
-- compareFlag = true  为对比时当前装配的芯片详情（左侧）
function mechaVoApi:showCpuCardSD(layerNum,parent,cardId,operateCallBack,planId,compareFlag,tabIdx,cardKey)
    require "luascript/script/game/scene/gamedialog/mecha/mechaCpuCardSD"
    local td = mechaCpuCardSD:new()
    local width, height = 470, 505
    if compareFlag == true then
        width, height = 292, 450
    end
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("playerInfo"), width = width, height = height, tabIdx = tabIdx, planId = planId, cardId = cardId, cardKey=cardKey, operateCallBack=operateCallBack, bkg="mecha_cardInfoBg.png", bkgRect=CCRect(22, 64, 1, 1), compareFlag=compareFlag}
    td:init(initData)
    return td
end

-- 显示cpu芯片分解小面板
function mechaVoApi:showCpuCardSaleSD(layerNum,parent,operateCallBack)
    require "luascript/script/game/scene/gamedialog/mecha/mechaCpuCardSaleSD"
    local td = mechaCpuCardSaleSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_cpu_btn1"), width = 530, height = 670, operateCallBack=operateCallBack}
    td:init(initData)
end

-- 显示机甲部位组装小面板
function mechaVoApi:showPartComposeSD(layerNum,parent,mechaId,mp,operateCallBack,closeCallBack)
    require "luascript/script/game/scene/gamedialog/mecha/mechaPartComposeSD"
    local td = mechaPartComposeSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 638, height = 206, mechaId=mechaId, mp = mp, operateCallBack=operateCallBack, bkg="mecha_composeBg.png", bkgRect=CCRect(0, 0, 638, 206), closeCallBack=closeCallBack }
    td:init(initData)
end

-- 显示核心方案装配小界面
function mechaVoApi:showCpuPlanEquipSD(layerNum,parent,showType,mechaId)
    require "luascript/script/game/scene/gamedialog/mecha/mechaPlanEquipSD"
    local td = mechaPlanEquipSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_cpu_planTitle"), width = 530, height = 600, showType=showType, mechaId=mechaId}
    td:init(initData)
end

-- 显示属性总览小界面
function mechaVoApi:showCpuAttDetailSD(layerNum,parent,planId)
    require "luascript/script/game/scene/gamedialog/mecha/mechaCpuAttDetailSD"
    local td = mechaCpuAttDetailSD:new()
    local sdH = 470
    if self:checkPrSwitchOpen() == true then
        -- 当前方案装配的程式信息
        local prNum = 0
        for i=1,4,1 do 
            local id = self:getCpuInfoByPlanId(planId, i)
            if id then
                local vo = self:getCardList(id)
                if vo and vo.equipedPr then
                    prNum = prNum + 1
                end
            end
        end
        sdH = sdH + math.ceil(prNum/2)*40
    end
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_cpu_attDetail"), width = 530, height = sdH, planId=planId}
    td:init(initData)
end

-- 显示芯片筛选小界面
function mechaVoApi:showCardFilterSelectSD(layerNum,parent,filterType,operateCallBack,initSelect)
    require "luascript/script/game/scene/gamedialog/mecha/mechaCardFilterSelectSD"
    local td = mechaCardFilterSelectSD:new()
    local width, height = 530, 480
    if filterType == 2 then
        width=400
        height=405
    end
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_cpu_filter_"..filterType), width = width, height = height, initSelect=initSelect, filterType = filterType, operateCallBack = operateCallBack, bkg="mecha_cardInfoBg.png", bkgRect=CCRect(22, 64, 1, 1)}
    td:init(initData)
end

-- 排兵布阵选择机甲小界面
function mechaVoApi:showFightSelectSD(layerNum,parent,troopType,operateCallBack,noTouch,displayMechaId)
    local function showDialog( ... )
        require "luascript/script/game/scene/gamedialog/mecha/mechaFightSelectSD"
        local td = mechaFightSelectSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_troop_selectTitle"), width = G_SW, height = 554, bkg="mecha_fight_selectBg.png", bkgRect=CCRect(0, 50, G_SW, 1)}
        initData.troopType = troopType
        initData.operateCallBack = operateCallBack
        initData.noTouch = noTouch
        initData.displayMechaId = displayMechaId
        td:init(initData)
    end
    self:requestInitData(showDialog)
end

-- 排兵布阵选择机甲小界面
function mechaVoApi:showFightSelectSD_jjsw(layerNum,parent,selectId,operateCallBack)
    local function showDialog( ... )
        local td = acJjswSelectSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("ac_jjsw_select_title"), width = G_SW, height = 554, bkg="mecha_fight_selectBg.png", bkgRect=CCRect(0, 50, G_SW, 1)}
        initData.selectId = selectId
        initData.operateCallBack = operateCallBack
        td:init(initData)
    end
    self:requestInitData(showDialog)
end

-- 显示控制室选择碎片
function mechaVoApi:showControlSelectSD(layerNum,parent,operateCallBack,selectTb,deviceIdx)
    require "luascript/script/game/scene/gamedialog/mecha/mechaControlSelectSD"
    local td = mechaControlSelectSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_control_selectProp"), width = 530, height = 540, selectTb=selectTb, operateCallBack=operateCallBack, deviceIdx=deviceIdx}
    td:init(initData)
end

-- 显示天赋技能的特殊效果介绍
function mechaVoApi:showTalentBuffSD(layerNum,parent,mechaId,tid,buffIdx)
    require "luascript/script/game/scene/gamedialog/mecha/mechaTalentBuffSD"
    local td = mechaTalentBuffSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 450, height = 200, mechaId=mechaId, tid=tid, buffIdx=buffIdx, bkg="mecha_talent_buffContentBg.png", bkgRect=CCRect(60, 43, 2, 2)}
    td:init(initData)
end

-- 显示机甲属性总览小界面
function mechaVoApi:showMechaAttrDetailSD(layerNum,parent,mechaId)
    require "luascript/script/game/scene/gamedialog/mecha/mechaAttrDetailSD"
    local td = mechaAttrDetailSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("mecha_attrShow_title"), width = 530, height = 735, mechaId=mechaId}
    td:init(initData)
end

-- 显示部位强化技能详情小界面
function mechaVoApi:showPartUpSkillDetailSD(layerNum,parent,skillKey)
    require "luascript/script/game/scene/gamedialog/mecha/mechaPartUpSkillDetailSD"
    local td = mechaPartUpSkillDetailSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 500, height = G_getLS(300,400), skillKey=skillKey, bkg="mecha_partUp_skillContentBg.png", bkgRect=CCRect(60, 43, 2, 2)}
    td:init(initData)
end

function mechaVoApi:getCfg(key)
    if key then
        return mechaCfg[key]
    else
        return mechaCfg
    end
end

-- 系统开启等级
function mechaVoApi:getOpenLv()
    return mechaVoApi:getCfg("levelLimit")
end

function mechaVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

-- 检查开关
function mechaVoApi:checkSwitch()
    return G_checkSwitchOpen("mechaSwitch")
end

function mechaVoApi:checkOpen()
    if self:checkSwitch() == true and self:checkOpenLv() == true then
        return true
    else
        return false
    end
end

function mechaVoApi:checkControlOpen()
    return G_checkSwitchOpen("mechaControlSwitch")
end

function mechaVoApi:initMechaList(data)
    self.mechaList = {}
    self.mechaNum = 0
    for k, v in pairs(data) do
        local vo = mechaVo:new()
        vo:initWithData(k, v)
        self.mechaList[k] = vo
        self.mechaNum = self.mechaNum + 1
    end
end

-- 获取可展示的机甲列表
function mechaVoApi:getMechaList(key)
    if self.mechaList then
        if key then
            return self.mechaList[key]
        else
            return self.mechaList
        end
    end
end

function mechaVoApi:getMechaListSort()
    local list = self:getMechaList()
    local bRet = {}
    for k, v in pairs(list) do
        table.insert(bRet, v)
    end
    local function sortFunc(a, b)
        if a and b and a.key and b.key then
            return tonumber(RemoveFirstChar(a.key)) < tonumber(RemoveFirstChar(b.key))
        end
        return false
    end
    table.sort(bRet, sortFunc)
    return bRet
end

function mechaVoApi:getMechaNameStr(mechaId)
    return getlocal("mecha_name_"..mechaId)
end

function mechaVoApi:getMechaUpgradePower(mechaId)
    local cfg = self:getUpgradeCfg(mechaId)
    if cfg and cfg.strength then
        return cfg.strength
    end
    return 0
end

function mechaVoApi:getMechaPower(mechaId)
    local planPower = self:getPlanPower(self:getMechaEquipPlan(mechaId))
    local lvPower = self:getMechaUpgradePower(mechaId)
    local partUpPower = self:getPartUpPowerTotal(mechaId)
    local totalPower = planPower + lvPower  + partUpPower
    if self:checkControlOpen() == true then
        local talentPower = self:getTalentPowerTotal(mechaId)
        totalPower = totalPower + talentPower
    end
    return math.ceil(totalPower)
end

-- 机甲状态： 0=未开放 1=可上阵 2=不可上阵(未解锁到位) 3=已派出
function mechaVoApi:getMechaStatus(mechaId)
    local status = 0
    if self:getCfg("mechaMakeList")[mechaId] == nil then
        return status
    end
    status = 2
    if self:getMechaUnlockPartNum(mechaId) >= self:getCfg("fightUnlock") then
        status = 1
    end
    if mechaTroopsVoApi:isOut(mechaId) == true then
        status = 3
    end
    return status
end

function mechaVoApi:getMechaMakeSchedule(mechaId)
    local cur = self:getMechaUnlockPartNum(mechaId)
    local max = #self:getCfg("mechaMakeList")[mechaId]
    return cur/max
end

function mechaVoApi:getMechaStatusStr(mechaId)
    return getlocal("mecha_status_"..self:getMechaStatus(mechaId))
end

function mechaVoApi:getMechaEquipPlan(mechaId)
    local planId = nil
    local vo = self:getMechaList(mechaId)
    if vo and vo:getPlan() then
        planId = vo:getPlan() ~= 0 and vo:getPlan() or nil
    end
    return planId
end
function mechaVoApi:getCpuCardColorSp(id)
    if id then
        local cardVo = self:getCardList(id)
        if cardVo then
            return "mecha_mainCpuCard"..cardVo:getColor()..".png"
        end
    end
    return "mecha_mainCpuCard1.png"
end

function mechaVoApi:getStorePropList(propKey, bagFlag)
    if propKey then
        return self.storeList[propKey] or 0
    else
        if bagFlag == true then
            local tmp = {mecha={}}
            for k,v in pairs(self.storeList) do
                -- if k ~= "e5" and k ~= "g1" then -- 领地玩法的两种道具不在仓库展示
                    local vo = {[k]=v}
                    table.insert(tmp.mecha,vo)
                -- end
            end
            return FormatItem(tmp) -- 按道具配置来排序
        end
        return self.storeList
    end
end

-- 更新道具数量
function mechaVoApi:setPropNum(propKey, addNum)
    local propList = mechaVoApi:getPropCfg()
    if propList[propKey] then
        local oldNum = self:getStorePropList(propKey)
        self.storeList[propKey] = oldNum + addNum
    end
end

function mechaVoApi:getCardNumAndMax()
    local curNum = self:getCardTotalNum()
    local maxNum = self:getCfg("chipMaxNum")
    maxNum = maxNum + self:getControlBuffValue(2)
    return curNum, maxNum
end

function mechaVoApi:getPlanList(planId)
    if planId then
        return self.planList[planId]
    else
        return self.planList
    end
end

-- 获取目标方案所属的机甲id
function mechaVoApi:getPlanEquipMecha(planId)
    if planId and self.planList[planId] and type(self.planList[planId]) == "table" and self.planList[planId][1] and self.planList[planId][1] ~= 0 then
        return self.planList[planId][1]
    end
end

-- 获取该方案装备的芯片组数据,pos=5则返回核心id,1~4返回装备的芯片id
function mechaVoApi:getCpuInfoByPlanId(planId, pos)
    if planId and self.planList[planId] and self.planList[planId][2] and self.planList[planId][2][pos] and self.planList[planId][2][pos] ~= 0 then
        return self.planList[planId][2][pos]
    end
end

function mechaVoApi:initCardList(data)
    self.cardList = {}
    self.cpuPosCardList = {}
    self.cardNum = 0
    for k, v in pairs(data) do
        local vo = mechaCardVo:new()
        vo:initWithData(k, v)
        self.cardList[k] = vo
        if self.cpuPosCardList[vo:getCpu()] == nil then
            self.cpuPosCardList[vo:getCpu()] = {}
        end
        if self.cpuPosCardList[vo:getCpu()][vo:getPos()] == nil then
            self.cpuPosCardList[vo:getCpu()][vo:getPos()] = {}
        end
        table.insert(self.cpuPosCardList[vo:getCpu()][vo:getPos()], vo)
        self.cardNum = self.cardNum + 1
    end
end

function mechaVoApi:getCardCfg(cid)
    return self:getCfg("chipList")[cid]
end

-- id:唯一id，后端随机生成
function mechaVoApi:getCardList(id)
    if id then
        return self.cardList[id]
    else
        return self.cardList
    end
end

function mechaVoApi:getCardListByCpuAndPos(cpuId, pos)
    if self.cpuPosCardList[cpuId] and self.cpuPosCardList[cpuId][pos] then
        return self.cpuPosCardList[cpuId][pos]
    end
    return {}
end

-- 获取此核心的芯片总数量
function mechaVoApi:getCardNumByCpu(cpuId)
    local bRet = 0
    for i=1,4 do
        local tmp = self:getCardListByCpuAndPos(cpuId, i)
        bRet = bRet + #tmp
    end
    return bRet
end

function mechaVoApi:getCardTotalNum()
    return self.cardNum
end

-- 通过方案id获取该核心能装备的所有芯片（不排除已装备的）
function mechaVoApi:getCpuCardByPlanAndPos(plan,pos)
    local bRet = {}
    local cpuId = self:getCpuIdByPlanId(plan)
    if cpuId then
        bRet = self:getCardListByCpuAndPos(cpuId, pos)
    end
    return bRet
end

-- 获取此方案可以装配的所有芯片
function mechaVoApi:getPlanCanEquipCards(plan,pos,noEquiped)
    local bRet = self:getCpuCardByPlanAndPos(plan,pos)
    if noEquiped == true then
        -- 过滤掉此方案已装备的芯片
        local tmp = {}
        for k,v in pairs(bRet) do
            if v:getPlan() == plan then
                table.insert(tmp,1,k)
            end
        end
        for k,v in pairs(tmp) do
            table.remove(bRet, v)
        end
    end
    return bRet
end

local attKeyIndexCfg = {"dmg","maxhp","arp","armor"}
local attFleetTypeCfg = {1,2,4,8}
local fleetAttIndexCfg = nil
local fleetAttMapCfg = nil
-- local attKeyIndexCfg2 = {["dmg"]=1,["maxhp"]=2,["accuracy"]=3,["evade"]=4,["crit"]=5,["anticrit"]=6,["arp"]=7,["armor"]=8,["critDmg"]=9,["decritDmg"]=10}
-- local attFleetTypeCfg2 = {["1"]=1,["2"]=2,["4"]=3,["8"]=4}

-- 获取船属性的顺序配置 战列舰攻击是第一位
function mechaVoApi:getFleetAttListCfg()
    if fleetAttIndexCfg == nil then
        fleetAttIndexCfg = {}
        fleetAttMapCfg = {}
        local idx = 0
        for k,v in pairs(attFleetTypeCfg) do
            for kk,vv in pairs(attKeyIndexCfg) do
                local str = getlocal("alienArms_ship_name"..v)..(G_getLS("", " "))..getlocal("property_"..vv)
                local tmp = {v,vv,str}
                table.insert(fleetAttIndexCfg,tmp)
                idx = idx + 1
                fleetAttMapCfg[v..vv] = idx 
            end
        end
    end
    return fleetAttIndexCfg, fleetAttMapCfg
end

function mechaVoApi:getIndexByFleetTypeAndAttKey(fleetType, attKey)
    local tmp1, tmp2 = self:getFleetAttListCfg()
    if tmp2 then
        return tmp2[fleetType..attKey]
    end
end

-- 获取此芯片包含几种选中的属性
function mechaVoApi:getCardHasFleetAttNum(cardVo,attList)
    local att = cardVo:getAtt()
    local bRet = {0,0,0,0} -- 第4位代表包含的数量，123位为优先级123的属性值，用于数量数量相同时，通过属性值高低排序
    for k,v in pairs(att) do
        local rCfg = self:getRandAttCfg(k)
        local idx = self:getIndexByFleetTypeAndAttKey(rCfg.shipType, rCfg.attrType)
        local priority = attList[tostring(idx)]
        if priority ~= nil then -- 优先级非空，此属性已被选择
            -- print("getIdx === ",idx,priority,rCfg.shipType,rCfg.attrType)
            bRet[4] = bRet[4] + 1
            bRet[priority] = v
            -- G_dayin(bRet)
        end
    end
    return bRet
end

-- 获取此方案可以装配的所有芯片（排序和筛选融合）
-- attList: 按照属性排序，最多三个属性，都有的优先级最高 key:属性id value:属性优先级
-- colorList: 按品质筛选
function mechaVoApi:getPlanCanEquipCardsWithFilter(plan,pos,attList,colorList,targetTb)
    -- print("getPlanCanEquipCardsWithFilter == ",plan,pos)
    -- G_dayin(attList)
    -- G_dayin(colorList)
    local tmp = targetTb or self:getPlanCanEquipCards(plan,pos)
    -- 品质高低排序
    local function sortFunc(a, b)
        if a and b then
            local ac = a:getColor()
            local bc = b:getColor()
            if ac == bc then
                local ap = self:getCpuCardPower(a.id)
                local bp = self:getCpuCardPower(b.id)
                return ap > bp
            end
            return a:getColor() > b:getColor()
        end
        return false
    end
    table.sort(tmp, sortFunc)
    
    local bRet = nil
    -- 有品质筛选
    if SizeOfTable(colorList) > 0 then
        bRet = {}
        for k,v in pairs(tmp) do
            if colorList[v:getColor()] == true then
                table.insert(bRet, v)
            end
        end
    end
    -- 有属性排序
    if SizeOfTable(attList) > 0 then
        if bRet == nil then
            bRet = G_clone(tmp)
        end
        -- 排序
        local function sortFunc(a, b)
            if a and b then
                aData = self:getCardHasFleetAttNum(a,attList)
                bData = self:getCardHasFleetAttNum(b,attList)
                if aData[4] ~= 0 or bData[4] ~= 0 then -- 有一个芯片包含
                    if aData[4] == bData[4] then -- 如果两个芯片包含的数量相同，则判断属性值高低
                        if aData[1] == bData[1] then -- 判断优先级为1的属性值高低
                            if aData[2] == bData[2] then -- 判断优先级为2的属性值高低
                                return aData[3] >= bData[3]
                            end
                            return aData[2] > bData[2]
                        end
                        return aData[1] > bData[1]
                    end
                    -- 不相同，数量多的排序靠前
                    return aData[4] >= bData[4]
                end
            end
            return false
        end
        table.sort(bRet, sortFunc)
    end
    return bRet or tmp
end

-- 通过唯一id找到芯片的cid
function mechaVoApi:getCardIdById(id)
    local vo = self:getCardList(id)
    return vo:getCid()
end

function mechaVoApi:getCardName(cid)
    local cfg = self:getCardCfg(cid)
    return getlocal("mecha_card_name",{self:getCpuName(cfg.core),cfg.num})
end

function mechaVoApi:getCpuSp(cpuId, callFunc)
    
    local sp = callFunc == nil and CCSprite:createWithSpriteFrameName(self:getCpuPic(cpuId)) or LuaCCSprite:createWithSpriteFrameName(self:getCpuPic(cpuId), callFunc)
    sp:setTag(cpuId)
    
    return sp
end

local cardRotationCfg = {0,1,3,2}
function mechaVoApi:getCardBgRotation(pos)
    return cardRotationCfg[pos]*90
end

function mechaVoApi:getCardBgPic(cid)
    local cfg = self:getCardCfg(cid)
    return "mecha_cardIconBg"..cfg.quality..".png"
end

-- 芯片图标
-- cid: 芯片配置key (非空，说明用于道具展示)
function mechaVoApi:getCardSp(id, checkTvScroll, layerNum, parent, clickHandler, cid)

    local function clickCardHandelr()
        if checkTvScroll ~= nil and checkTvScroll() == false then
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showCpuCardSD(layerNum, parent, id, nil, nil, nil, nil, cid)
    end

    local vo = self:getCardList(id)
    local cardKey = cid or vo:getCid()
    local cfg = self:getCardCfg(cardKey)
    local bgSp = LuaCCSprite:createWithSpriteFrameName(self:getCardBgPic(cardKey), clickHandler or clickCardHandelr)
    local sp = CCSprite:createWithSpriteFrameName(self:getCpuPic(cfg.core))
    sp:setPosition(getCenterPoint(bgSp))
    bgSp:addChild(sp)

    bgSp:setRotation(self:getCardBgRotation(cfg.num))
    sp:setRotation(-self:getCardBgRotation(cfg.num))

    sp:setScale(90/G_getH(sp))

    -- 是否装配程式的标识
    if mechaVoApi:checkPrSwitchOpen() == true and vo and vo.equipedPr then
        local equipPr = vo.equipedPr -- 当前装配的程式
        if equipPr then
            local proCfg = mechaVoApi:getPrCfg(equipPr)
            local equipFlagSp = G_addSp(sp, ccp(G_getW(sp)/2, -15), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, tag=99})
            equipFlagSp:setScale(1/(90/G_getH(sp))*1.5)
        end
    end

    return bgSp
end

function mechaVoApi:getCpuPic(cpuId)
    if cpuId then
        return "mecha_cpuIcon"..cpuId..".png"
    else
        return "mecha_cpuIcon1.png"
    end
end

function mechaVoApi:getCpuName(cpuId)
    if cpuId == nil then
        return ""
    end
    return getlocal("mecha_cpu_name_"..cpuId)
end

function mechaVoApi:getCpuDesc(cpuId)
    local cfg = self:getCfg("coreList")[cpuId]
    local str5 = nil
    local str6 = nil
    if cfg.attrType[1] then
        str5 = getlocal("property_"..cfg.attrType[1])
    end
    if cfg.attrType[2] then
        str6 = getlocal("property_"..cfg.attrType[2])
    end
    local value1 = cfg.value1 or 0
    local value2 = cfg.value2 or 0
    local value3 = cfg.value3 or 0
    local value4 = cfg.value4 or 0
    value1 = value1 < 1 and value1*100 or value1
    value2 = value2 < 1 and value2*100 or value2
    value3 = value3 < 1 and value3*100 or value3
    value4 = value4 < 1 and value4*100 or value4
    return getlocal("mecha_cpu_desc_"..cpuId,{value1,value2,value3,value4,str5,str6})
end

-- 返回该方案的cpuId
function mechaVoApi:getCpuIdByPlanId(planId)
    return self:getCpuInfoByPlanId(planId, 5)
end

function mechaVoApi:getMechaCpuId(mechaId)
    local planId = self:getMechaEquipPlan(mechaId)
    if planId then
        return mechaVoApi:getCpuIdByPlanId(planId)
    end
end

-- 获取芯片组缩略图
function mechaVoApi:getPlanCpuColorGroup(planId, parent, pos, layerNum, touchNum, callFunc, anchor, childNum, noTouch)
    local bg = G_addSp(parent, pos, "mecha_mainCpuBg.png", {noTouch=noTouch, layerNum=layerNum, touchNum=touchNum, callFun=callFunc, anchorCcp=anchor or ccp(0.5,0.5), childNum=childNum or 10})
    local posTb = {ccp(11,G_getH(bg)-11),ccp(G_getW(bg)-11,G_getH(bg)-11),ccp(11,11),ccp(G_getW(bg)-11,11)}
    local cpuId = nil
    if planId then
        cpuId = self:getCpuIdByPlanId(planId)
    end
    local cpuSp = G_addSp(bg, ccp(G_getW(bg)/2, G_getH(bg)/2), self:getCpuPic(cpuId), {scale=0.27, tag=5, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    if cpuId == nil then
        cpuSp:setVisible(false)
    end
    for k = 1, 4, 1 do
        local id = self:getCpuInfoByPlanId(planId, k)
        local sp = G_addSp(bg, ccp(posTb[k].x, posTb[k].y), self:getCpuCardColorSp(id), {tag=k, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        sp:setRotation(self:getCardBgRotation(k))
        if planId == nil or id == nil then
            sp:setVisible(false)
        end
    end
    
    return bg
end

-- 获取芯片组缩略图(战报使用，固定数据，无法点击)
function mechaVoApi:getPlanCpuColorGroupForReport(cpuData, parent, pos, anchor, childNum)
    local bg = G_addSp(parent, pos, "mecha_mainCpuBg.png", {noTouch=true, anchorCcp=anchor or ccp(0.5,0.5), childNum=childNum or 10})
    local posTb = {ccp(12,G_getH(bg)-12),ccp(G_getW(bg)-12,G_getH(bg)-12),ccp(12,12),ccp(G_getW(bg)-12,12)}
    local cpuId = cpuData and cpuData[5] or nil
    if cpuId and cpuId ~= 0 then
        G_addSp(bg, ccp(G_getW(bg)/2, G_getH(bg)/2), self:getCpuPic(cpuId), {scale=0.27, tag=5, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    end
    for k = 1, 4, 1 do
        local cid = cpuData and cpuData[k] or nil
        if cid and cid ~= 0 then
            local cardCfg = self:getCardCfg(cid)
            if cardCfg then
                local sp = G_addSp(bg, ccp(posTb[k].x, posTb[k].y), "mecha_mainCpuCard"..cardCfg.quality..".png", {tag=k, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                sp:setRotation(self:getCardBgRotation(k))
            end
        end
    end
    return bg
end

function mechaVoApi:refreshMechaCpuColorGroup(mechaId, groupBg)
    local planId = self:getMechaEquipPlan(mechaId)
    local cpuId = self:getCpuIdByPlanId(planId)
    if cpuId then -- 有核心
        for k = 1, 5, 1 do
            local sp = tolua.cast(groupBg:getChildByTag(k),"CCSprite")
            if sp then
                local id = self:getCpuInfoByPlanId(planId, k)
                local pic = k == 5 and self:getCpuPic(cpuId) or self:getCpuCardColorSp(id)
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
                sp:setDisplayFrame(frame)
                if id == nil then
                    sp:setVisible(false)
                else
                    sp:setVisible(true)
                end
            end
        end
    else -- 没核心 全移除
        for k = 1, 5, 1 do
            local sp = tolua.cast(groupBg:getChildByTag(k),"CCSprite")
            if sp then
                sp:setVisible(false)
            end
        end
    end
end

function mechaVoApi:getRandAttCfg(key)
    return self:getCfg("chipAttrList")[key]
end

-- 格式化数值
function mechaVoApi:formatValue(value, attCfg)
    if attCfg.paramType == 1 then
        return (value * 100) .. "%"
    else
        return value
    end
end

-- 获取随机属性
function mechaVoApi:getCardAttStr(key, value)
    local cfg = self:getRandAttCfg(key)
    if cfg then
        return getlocal("alienArms_ship_name"..cfg.shipType)..(G_getLS("", " "))..getlocal("property_"..cfg.attrType), "+"..self:formatValue(value, cfg)
    end
end

-- 获取当前所有芯片(有顺序,过滤掉已经装备的)
function mechaVoApi:getAllCard(noLock)
    local tmp = self:getCardList()
    local bRet = {}
    for k,v in pairs(tmp) do
        if v:getPlan() == nil then
            if noLock == true and v:getLock() == 1 then
            else
                table.insert(bRet, v)
            end
        end
    end
    return bRet
end

-- 获取芯片分解总共获得的粉末
function mechaVoApi:computeCardSaleGetNum(list)
    local tmp = {}
    local controlAdd = self:getControlBuffValue(1)

    local transProp = {mecha={{cf1=0,index=1}}}
    if self:checkPrSwitchOpen() == true then
        transProp = {mecha={{cf2=0,index=1},{cf1=0,index=2}}}
    end
    local propFormat = FormatItem(transProp, nil, true)
    if list == nil or #list == 0 then
        do return propFormat end
    end

    local cfNumTb = {cf1=0, cf2=0}

    for k,v in pairs(list) do
        local cardVo = self:getCardList(v)
        local cid = cardVo:getCid()
        if tmp[cid] == nil then
            tmp[cid] = FormatItem(self:getCardCfg(cid).trans,nil,true)[1].num
            tmp[cid] = math.floor(tmp[cid] * (1 + controlAdd))
        end
        cfNumTb["cf1"] = cfNumTb["cf1"] + tmp[cid]

        -- 芯片携带程式分解时需要返还的粉末数量
        if self:checkPrSwitchOpen() == true and cardVo.equipedPr and cardVo.equipedPr ~= "" then
            local prDisposeGet = self:getPrCfg(cardVo.equipedPr).trans
            local getProp = FormatItem(prDisposeGet, nil, true)
            for k, v in pairs(getProp) do
                cfNumTb[v.key] = cfNumTb[v.key] + v.num
            end
        end
    end
    for k, v in pairs(propFormat) do
        v.num = cfNumTb[v.key]
    end

    return propFormat
end

-- 获取控制室设备名称
function mechaVoApi:getDeviceName(idx)
    return getlocal("mecha_device_name_"..idx)
end

function mechaVoApi:getDeviceLv(idx)
    local lv = 0
    if self.controlList["i"..idx] and self.controlList["i"..idx][1] then
        lv = self.controlList["i"..idx][1]
    end
    return lv
end

function mechaVoApi:getDeviceUpgradeLv(idx)
    local grade = 0
    if self.controlList["i"..idx] and self.controlList["i"..idx][2] then
        grade = self.controlList["i"..idx][2]
    end
    return grade
end

function mechaVoApi:getDeviceCurExp(idx)
    local exp = 0
    if self.controlList["i"..idx] and self.controlList["i"..idx][3] then
        exp = self.controlList["i"..idx][3]
    end
    return exp
end

-- 获取控制室仪器当前等级升级所需的经验值
function mechaVoApi:getDeviceMaxExp(idx)
    local lv = self:getDeviceLv(idx)
    local cfg = self:getDeviceCfg(idx, lv + 1)
    if cfg then
        return cfg.expNeed
    end
    return 0
end

-- 获取控制室仪器当前升到上限等级需要多少经验
function mechaVoApi:getDeviceExpToLimitLv(idx)
    local cur = self:getDeviceLv(idx)
    local limit = self:getDeviceLimitLv(idx)
    local exp = 0
    if limit > cur then
        for lv = cur + 1, limit, 1 do
            local cfg = self:getDeviceCfg(idx, lv)
            exp = exp + cfg.expNeed
        end
    end
    return exp
end

function mechaVoApi:getDeviceStatus(idx)
    local curLv = self:getDeviceLv(idx)
    local curLvCfg = self:getDeviceCfg(idx, curLv)
    if curLvCfg and curLvCfg.icost ~= nil then
        local grade = self:getDeviceUpgradeLv(idx)
        if grade and grade < curLv then
            return 1 -- 待突破等级上限
        end
    end
    local nextLvCfg = self:getDeviceCfg(idx, curLv + 1)
    if nextLvCfg == nil then
        return 2 -- 满级
    end
    return 0 -- 可升级
end

-- 控制室升级道具列表
function mechaVoApi:getMechaControlExpPropList(isCheck)
    local tmp = self:getStorePropList(nil, true)
    local bRet = {}
    local cfg = self:getCfg("controlExp")
    -- 先找经验道具
    for k,v in pairs(tmp) do
        if cfg[v.key] == 1 then
            table.insert(bRet, v)
        end
    end
    if isCheck ~= true then -- 如果是检测是否能升级控制室，则不检测机甲碎片
        -- 再找机甲部位碎片
        for k,v in pairs(tmp) do
            if v.eType == "mf" then
                table.insert(bRet, v)
            end
        end
    end
    return bRet
end

function mechaVoApi:getControlPropExp(key)
    return self:getCfg("propList")[key]["exp"]
end

-- 控制室计算所选碎片获取经验总数
function mechaVoApi:computeControlPropExp(tb)
    local exp = 0
    for k,v in pairs(tb) do
        local key, num = k, v
        if type(v) == "table" then
            key = v.key
            num = v.num
        end
        exp = exp + self:getControlPropExp(key) * num
    end
    return exp
end

-- 获取当前仪器的上限等级
function mechaVoApi:getDeviceLimitLv(idx)
    local curLv = self:getDeviceLv(idx)
    if curLv == 0 then
        curLv = curLv + 1
    end
    local cfg = self:getDeviceCfg(idx, curLv)
    return cfg.LvLimit
end

function mechaVoApi:computeControlNextLv(idx,selectTb)
    local cur = self:getDeviceLv(idx)
    local startLv = cur + 1
    local curExp = self:getDeviceCurExp(idx)
    local exp = 0
    local bRet = nil
    local lvCfg = self:getCfg("control")[idx]
    local addExp = self:computeControlPropExp(selectTb)
    for lv = startLv, #lvCfg, 1 do
        exp = exp + lvCfg[lv].expNeed
        if (addExp + curExp) >= exp then
            -- 经验够升到此等级
            bRet = lv
        else
            do break end
        end
    end
    return bRet
end

function mechaVoApi:checkDeviceCanUpgrade(idx)
    local status = self:getDeviceStatus(idx)
    if status == 2 then
        return false
    elseif status == 0 then
        local needExp = self:getDeviceMaxExp(idx) - self:getDeviceCurExp(idx)
        local totalPropTb = self:getMechaControlExpPropList(true)
        if self:computeControlPropExp(totalPropTb) >= needExp then
            return true
        else
            return false
        end
    elseif status == 1 then
        local cfg = mechaVoApi:getDeviceCfg(idx, self:getDeviceLv(idx))
        local item = FormatItem(cfg.icost,nil,true)[1]
        if self:getStorePropList(item.key) >= item.num then
            return true
        else
            return false
        end
    end
end

function mechaVoApi:checkControlCanUpgrade()
    local cfg = self:getCfg("control")
    for k,v in pairs(cfg) do
        if self:checkDeviceCanUpgrade(k) == true then
            return true
        end
    end
    return false
end


-- 获取控制室内政buff加成
function mechaVoApi:getControlBuffValue(idx)
    local bRet = 0
    local deviceLv = self:getDeviceLv(idx)
    if deviceLv and deviceLv > 0 then
        local deviceCfg = self:getDeviceCfg(idx, deviceLv)
        if deviceCfg and deviceCfg.buffValue then
            bRet = deviceCfg.buffValue
        end
    end
    return bRet
end

function mechaVoApi:getDeviceCfg(idx, lv)
    local cfg = self:getCfg("control")
    return cfg[idx][lv]
end

function mechaVoApi:getPartNameAndDesc(mp)
    return getlocal("mecha_part_name_"..mp), getlocal("mecha_part_desc_"..mp)
end

-- 机甲部位是否已组装
function mechaVoApi:checkPartUnlock(mechaId, mp)
    local vo = self:getMechaList(mechaId)
    if vo and vo.part and vo.part[mp] == 1 then
        return true
    else
        return false
    end
end

function mechaVoApi:getMechaUnlockPartNum(mechaId)
    local cfg = self:getCfg("mechaMakeList")[mechaId]
    local num = 0
    for k,v in pairs(cfg) do
        if self:checkPartUnlock(mechaId, v.mp) == true then
            num = num + 1
        end
    end
    return num
end

-- 获取部位碎片数量
function mechaVoApi:getPartPropNum(mechaId, mp)
    local num = 0
    local need = FormatItem(self:getCfg("mechaMakeList")[mechaId][mp].make)[1]
    num = self:getStorePropList(need.key) or 0
    return num
end

function mechaVoApi:getMechaLv(mechaId)
    local vo = self:getMechaList(mechaId)
    if vo and vo.lv then
        return vo.lv
    end
    return 0
end

function mechaVoApi:getMechaMaxLv(mechaId)
    local cfg = self:getCfg("mechaBase")[mechaId]
    return cfg.lvMax
end

function mechaVoApi:getUpgradeCfg(mechaId, lv)
    return self:getCfg("mechaLevel")[mechaId][lv or self:getMechaLv(mechaId)]
end

function mechaVoApi:getUpgradeAttKeyByIdx(idx)
    local tmp = {"dmgrate","hprate","spValue"}
    return tmp[idx]
end

function mechaVoApi:getUpgradeAttKeyName(key,mechaId)
    if key == "dmgrate" then
        return getlocal("mecha_upgrade_attWord1")
    elseif key == "hprate" then
        return getlocal("mecha_upgrade_attWord2")
    elseif key == "spValue" then
        return getlocal("mecha_upgrade_attackType"..self:getMechaSpType(mechaId))
    end
end

function mechaVoApi:getMechaUpgradeAttValue(mechaId, attKey, lv)
    local cfg = self:getUpgradeCfg(mechaId, lv)
    if cfg then
        return cfg.attr[attKey]
    end
    return 0
end

function mechaVoApi:formatUpgradeAtt(value,key)
    if G_checkIsSameString(key, "spValue") then
        return value
    else
        return (value*100).."%"
    end
end

function mechaVoApi:getMechaCurExp(mechaId)
    local vo = self:getMechaList(mechaId)
    if vo and vo.curExp then
        return vo.curExp
    end
    return 0
end

function mechaVoApi:getCpuCorePower(cpuId)
    local cfg = self:getCfg("coreList")[cpuId]
    return cfg.strength
end

function mechaVoApi:getCpuCardPower(cardId)
    local vo = self:getCardList(cardId)
    local bRet = 0
    if vo then
        local att = vo:getAtt()
        for k,v in pairs(att) do
            local cfg = self:getCfg("chipAttrList")[k]
            bRet = bRet + cfg.strengthR * v
        end

        local equipedPr = vo.equipedPr
        if equipedPr and self:checkPrSwitchOpen()==true then
            local prCfg = self:getPrCfg(equipedPr)
            bRet = bRet + prCfg.strength
        end
    end
    return math.ceil(bRet)
end

function mechaVoApi:getPlanPower(planId)
    local bRet = 0
    for i=1,5,1 do
        local id = self:getCpuInfoByPlanId(planId, i)
        if id then
            if i < 5 then
                bRet = bRet + self:getCpuCardPower(id)
            else
                bRet = bRet + self:getCpuCorePower(id)
            end
        end
    end
    return bRet
end

function mechaVoApi:getPlanTotalAtt(planId)
    local tmp = {} -- 相同属性合并到一起
    for i=1,4,1 do 
        local id = self:getCpuInfoByPlanId(planId, i)
        if id then
            local vo = self:getCardList(id)
            local att = vo:getAtt()
            for k,v in pairs(att) do
                if tmp[k] == nil then
                    tmp[k] = v
                else
                    tmp[k] = tmp[k] + v
                end
            end
        end
    end
    return tmp
end

-- 格式化方案属性
function mechaVoApi:formatPlanAtt(att)
    local tmp = {}
    local bRet = {}
    local addIdx = 0
    for k,v in pairs(att) do
        local cfg = self:getCfg("chipAttrList")[k]
        local str1 = getlocal("alienArms_ship_name"..cfg.shipType)..(G_getLS("", " "))..getlocal("property_"..cfg.attrType)
        if tmp[str1] == nil then
            addIdx = addIdx + 1
            tmp[str1] = addIdx
            local str2 = v
            if cfg.paramType == 1 then
                str2 = "+" .. (str2 * 100) .. "%"
            else
                str2 = "+" .. str2
            end
            table.insert(bRet,{str1, str2, self:getIndexByFleetTypeAndAttKey(cfg.shipType, cfg.attrType), G_ColorWhite, v, k})
        else
            local idx = tmp[str1]
            local value = bRet[idx]
            value[5] = value[5] + v
            local str2 = value[5]
            if cfg.paramType == 1 then
                str2 = "+" .. (str2 * 100) .. "%"
            else
                str2 = "+" .. str2
            end
            value[2] = str2
        end
    end
    -- 排序
    local function sortFunc(a, b)
        if a and b and a[3] and b[3] then
            return a[3] < b[3]
        end
        return false
    end
    table.sort(bRet, sortFunc)
    return bRet
end

-- 初始化芯片id对应的planId，防止以后查询芯片装备方案id麻烦
function mechaVoApi:initCardPlanList()
    self.cardPlanList = {}
    local tmp = self:getPlanList()
    for k,v in pairs(tmp) do
        for i=1,4,1 do
            local id = self:getCpuInfoByPlanId(k,i)
            local equipPlanId = k
            if id and equipPlanId then
                self.cardPlanList[id] = equipPlanId
            end
        end
    end
end

function mechaVoApi:getCardEquipPlanId(id)
    return self.cardPlanList[id]
end

function mechaVoApi:getBuildShowMechaId()
    if self.showMechaId and self.showMechaId ~= 0 then
        return self.showMechaId
    end
    return "m1"
end

function mechaVoApi:getMechaUpgradeMaxNeedExp(mechaId)
    local cur = self:getMechaLv(mechaId)
    local lvUpCfg = self:getCfg("mechaLevel")[mechaId]
    local maxLv = lvUpCfg[#lvUpCfg].mLevel
    local exp = 0
    if cur >= maxLv then
        return exp -- 已经满级
    end
    local curExp = self:getMechaCurExp(self.mechaId)
    exp = exp - curExp
    for lv = (cur + 1), maxLv, 1 do
        exp = exp + lvUpCfg[lv].expNeed
    end
    return exp
end

function mechaVoApi:getMechaUpgradeNeedExp(mechaId)
    local cur = self:getMechaLv(mechaId)
    local lvUpCfg = self:getCfg("mechaLevel")[mechaId]
    local maxLv = lvUpCfg[#lvUpCfg].mLevel
    local exp = 0
    if cur >= maxLv then
        return exp -- 已经满级
    end
    local curExp = self:getMechaCurExp(self.mechaId)
    exp = exp - curExp + lvUpCfg[cur + 1].expNeed
    return exp
end

function mechaVoApi:getMechaBody(mechaId,parent,pos,clickHandler,layerNum,touchNum)

    local pic = "mecha_"..mechaId.."_action1.png"
    local scale = 1.15
    if mechaId == "m6" then
        scale = 1.05
        pic = "mecha_m6_action_attack1.png"
        pos.y = pos.y + 110
    end

    if mechaId == "m2" then
        pos.y = pos.y - 40
    end

    local mechaSp = G_addSp(parent, pos, pic, {scale=scale,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    if mechaId == "m3" then
        mechaSp:setScale(0.95)
    end
    local mechaTouchSp = G_addSp(mechaSp, getCenterPoint(mechaSp), pic, {layerNum=layerNum, touchNum=touchNum, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
    mechaTouchSp:setVisible(false)

    self:playMechaBodyEffect(mechaId, mechaSp)

    return mechaSp
end

function mechaVoApi:playMechaBodyEffect(mechaId,mechaSp)
    if mechaId == "m1" then
        self:bodyAction_m1(mechaSp)
    elseif mechaId == "m2" then
        self:bodyAction_m2(mechaSp)
    elseif mechaId == "m3" then
        -- self:bodyAction_m3(mechaSp)
        self:bodyAction_m3New(mechaSp)
    elseif mechaId == "m4" then
        self:bodyAction_m4(mechaSp)
    elseif mechaId == "m5" then
        self:bodyAction_m5(mechaSp)
    elseif mechaId == "m6" then
        self:bodyAction_m6(mechaSp)
    end
end

function mechaVoApi:bodyAction_m1(mechaSp)
    local action1 = G_getImageSequenceAnimate("mecha_m1_action", 1, 8, 0.25)
    local action2 = G_getImageSequenceAnimate("mecha_m1_action", 1, 8, 0.25)
    local action3 = G_getImageSequenceAnimate("mecha_m1_action", 1, 8, 0.25)
    local action4 = G_getImageSequenceAnimate("mecha_m1_action", 1, 8, 0.25)
    local action5 = G_getImageSequenceAnimate("mecha_m1_action", 9, 15, 0.3)
    local action6 = G_getImageSequenceAnimate("mecha_m1_action", 16, 18, 0.3)

    local function showFire1()
        -- 炮筒开火
        local leftFireSp = G_addOneEff(mechaSp, ccp(305,530), 8, "mecha_bodyEff_fire_", {isOne=true,anchorCcp=ccp(0.88,0.5),delay=0.1,childNum=1,isblend=false})
        leftFireSp:setRotation(30)
        local rightFireSp = G_addOneEff(mechaSp, ccp(365,535), 8, "mecha_bodyEff_fire_", {isOne=true,anchorCcp=ccp(0.12,0.5),delay=0.1,childNum=1,isblend=false})
        rightFireSp:setRotation(-30)
        rightFireSp:setFlipX(true)
    end
    local action7 = CCCallFunc:create(showFire1)

    local function showFire2()
        -- 右臂炮火
        G_addOneEff(mechaSp, ccp(375,400), 8, "mecha_bodyEff_fire2_", {isOne=true,delay=0.1,childNum=1,isblend=false})
    end
    local action8 = CCCallFunc:create(showFire2)

    local seq = G_getActionSequence({action1,action2,action3,action4,action5,action7,action8,action6})
    mechaSp:runAction(CCRepeatForever:create(seq))

    -- 底层烟雾特效
    G_addOneEff(mechaSp, ccp(G_getW(mechaSp)/2,G_getH(mechaSp)/2), 10, "mecha_bodyEff_smoke_", {scale=2,delay=0.1,childNum=-1,isblend=false,})
end

function mechaVoApi:bodyAction_m2(mechaSp)
    local time = 0.15

    local leftHandEffctSp = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_left1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    leftHandEffctSp:setVisible(false)
    G_setBlendFunc(leftHandEffctSp, GL_SRC_ALPHA, GL_ONE)

    local rightHandEffctSp = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_right1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    rightHandEffctSp:setVisible(false)
    G_setBlendFunc(rightHandEffctSp, GL_SRC_ALPHA, GL_ONE)

    local eyeEffctSp = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_eye1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    eyeEffctSp:setVisible(false)
    G_setBlendFunc(eyeEffctSp, GL_SRC_ALPHA, GL_ONE)

    local handFireEffctSp = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_fire1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    handFireEffctSp:setVisible(false)
    G_setBlendFunc(handFireEffctSp, GL_SRC_ALPHA, GL_ONE)

    local glowSp1 = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_glow1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    glowSp1:setOpacity(0)
    G_setBlendFunc(glowSp1, GL_SRC_ALPHA, GL_ONE)

    local glowSp2 = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m2_action_glow2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    glowSp2:setOpacity(0)
    G_setBlendFunc(glowSp2, GL_SRC_ALPHA, GL_ONE)

    local function showEffect(sp,pic,num,per)
        if G_isNull(sp) then
            do return end
        end
        local action = G_getImageSequenceAnimate(pic, 1, num, per or time)
        local function cbFunc()
            if G_isNull(sp) then
                do return end
            end
            sp:setVisible(false)
        end
        local cb = CCCallFunc:create(cbFunc)
        sp:setVisible(true)
        sp:runAction(G_getActionSequence({action,cb}))
    end

    -- 左侧爪子特效
    local function func1()
        showEffect(leftHandEffctSp,"mecha_m2_action_left",6)
    end
    -- 右侧侧爪子特效
    local function func2()
        showEffect(rightHandEffctSp,"mecha_m2_action_right",6)
    end
    -- 眼睛特效
    local function func3()
        showEffect(eyeEffctSp,"mecha_m2_action_eye",6)
        local fade1 = CCFadeTo:create(time*3, 255)
        local fade2 = CCFadeTo:create(time*3, 0)
        glowSp1:runAction(G_getActionSequence({fade1,fade2}))
    end
    -- 爪子火特效
    local function func4()
        showEffect(handFireEffctSp,"mecha_m2_action_fire",11,0.075)
        local fade1 = CCFadeTo:create(time*3, 255)
        local fade2 = CCFadeTo:create(time*3, 0)
        glowSp2:runAction(G_getActionSequence({fade1,fade2}))
    end
    local cb1 = CCCallFunc:create(func1)
    local cb2 = CCCallFunc:create(func2)
    local cb3 = CCCallFunc:create(func3)
    local cb4 = CCCallFunc:create(func4)
    local action01 = G_getImageSequenceAnimate("mecha_m2_action", 1, 6, time+0.1)
    local action02 = G_getImageSequenceAnimate("mecha_m2_action", 1, 6, time+0.1)
    local action03 = G_getImageSequenceAnimate("mecha_m2_action", 1, 6, time+0.1)
    local action1 = G_getImageSequenceAnimate("mecha_m2_action", 1, 6, time+0.1)
    local action2 = G_getImageSequenceAnimate("mecha_m2_action", 7, 9, time)
    local action3 = G_getImageSequenceAnimate("mecha_m2_action", 9, 9, time, nil, 5)
    local action4 = G_getImageSequenceAnimate("mecha_m2_action", 10, 10, time, nil, 5)
    local action5 = G_getImageSequenceAnimate("mecha_m2_action", 11, 13, time)
    local action6 = G_getImageSequenceAnimate("mecha_m2_action", 1, 6, time+0.1)
    local seq = G_getActionSequence({action01,action02,action03,cb1,action1,action2,cb3,action3,cb4,action4,action5,cb2,action6})
    mechaSp:runAction(CCRepeatForever:create(seq))
end

function mechaVoApi:bodyAction_m3New(mechaSp) -- 临时展示的动画
    -- 身体待机动画
    local action01 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
    local seq = G_getActionSequence({action01})
    mechaSp:runAction(CCRepeatForever:create(seq))

    -- 待机手特效
    local handSp = G_addOneEff(mechaSp, ccp(165, G_getH(mechaSp)/2+68), 9, "mecha_m3_action_hand", {startIdx=0,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
    handSp:runAction(CCRepeatForever:create(G_getActionSequence({CCMoveTo:create(0.5, ccp(160, G_getH(mechaSp)/2+58)), CCMoveTo:create(1, ccp(165, G_getH(mechaSp)/2+68)), CCMoveTo:create(1, ccp(160, G_getH(mechaSp)/2+58)), CCMoveTo:create(0.5, ccp(165, G_getH(mechaSp)/2+68))})))
end
function mechaVoApi:bodyAction_m3(mechaSp)
    -- 待机1
    local action01 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
    local action02 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
    local action03 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
    local action04 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)

    -- 待机手特效
    local handSp = G_addOneEff(mechaSp, ccp(165, G_getH(mechaSp)/2+68), 9, "mecha_m3_action_hand", {startIdx=0,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5)})
    handSp:runAction(CCRepeatForever:create(G_getActionSequence({CCMoveTo:create(0.5, ccp(160, G_getH(mechaSp)/2+58)), CCMoveTo:create(1, ccp(165, G_getH(mechaSp)/2+68)), CCMoveTo:create(1, ccp(160, G_getH(mechaSp)/2+58)), CCMoveTo:create(0.5, ccp(165, G_getH(mechaSp)/2+68))})))
    -- 待机手的渐隐渐显
    local function handFade(isShow, callFunc)
        if handSp then
            local acArr = {}
            -- if isShow == true then
            --     table.insert(acArr, CCFadeIn:create(3))
            -- else
            --     table.insert(acArr, CCFadeOut:create(3))
            -- end
            handSp:setVisible(isShow)

            if callFunc then
                table.insert(acArr, CCCallFunc:create(callFunc))
            end
            handSp:runAction(G_getActionSequence(acArr))
        end
    end

    -- 攻击身体
    local fightBody = G_addSp(mechaSp, ccp(G_getW(mechaSp)/2+2, G_getH(mechaSp)/2), "mecha_m3_action_bodyFight0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    fightBody:setVisible(false)

    -- 攻击武器
    local weaponMoveSp = G_addSp(mechaSp, ccp(G_getW(mechaSp)/2, G_getH(mechaSp)/2), "mecha_m3_action_weapon0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    weaponMoveSp:setVisible(false)

    -- 武器静帧
    local weaponStopSp = G_addSp(mechaSp, ccp(G_getW(mechaSp)/2, G_getH(mechaSp)/2), "mecha_m3_action_weaponStop.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    weaponStopSp:setVisible(false)

    -- 武器静帧特效
    local stopEffSpArr = {}
    local effPos = {ccp(G_getW(mechaSp)/2-125, G_getH(mechaSp)/2+218), ccp(G_getW(mechaSp)/2, G_getH(mechaSp)/2+298), ccp(G_getW(mechaSp)/2+112, G_getH(mechaSp)/2+218)}
    for i = 1, 3, 1 do
        local weaponStopEffSp = G_addSp(mechaSp, effPos[i], "mecha_m3_action_weaponLight0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        weaponStopEffSp:setVisible(false)
        table.insert(stopEffSpArr, weaponStopEffSp)
    end

    -- 攻击武器特效
    local weaponEffSpArr = {}
    local weaponEffPos = {ccp(G_getW(mechaSp)/2-125, G_getH(mechaSp)/2+353), ccp(G_getW(mechaSp)/2+2, G_getH(mechaSp)/2+433), ccp(G_getW(mechaSp)/2+115, G_getH(mechaSp)/2+353)}

    for i = 1, 3, 1 do
        local weaponEffSp = G_addSp(mechaSp, weaponEffPos[i], "mecha_m3_action_line0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        weaponEffSp:setVisible(false)
        table.insert(weaponEffSpArr, weaponEffSp)
    end

    local function showWeaponEff()
        for i = 1, 3, 1 do
            -- 2个循环
            local weaponEff01 = G_getImageSequenceAnimate("mecha_m3_action_line", 0, 4, 0.1)
            local weaponEff02 = G_getImageSequenceAnimate("mecha_m3_action_line", 0, 4, 0.1)

            local effSp = weaponEffSpArr[i]
            local function showSp()
                effSp:setVisible(true)
            end
            local function hideSp()
                effSp:setVisible(false)
            end
            effSp:runAction(G_getActionSequence({CCDelayTime:create(0.9), CCCallFunc:create(showSp), weaponEff01, weaponEff02, CCCallFunc:create(hideSp)}))
        end
    end
    -- 攻击飘带动画
    local ribbonSp = G_addSp(mechaSp, ccp(G_getW(mechaSp)/2, G_getH(mechaSp)/2), "mecha_m3_action_ribbon0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1})
    ribbonSp:setVisible(false)
    
    local function showIdle2()
        local function hideOtherSp()
            fightBody:setVisible(false)
            mechaSp:setOpacity(255)
            handSp:setVisible(true)
            weaponMoveSp:setVisible(false)
            weaponStopSp:setVisible(false)
            for i = 1, 3, 1 do
                stopEffSpArr[i]:setVisible(false)
                weaponEffSpArr[i]:setVisible(false)
            end
            ribbonSp:setVisible(false)
        end
        handFade(true, hideOtherSp)

        local action11 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
        local action12 = G_getImageSequenceAnimate("mecha_m3_action", 0, 6, 0.2)
        mechaSp:runAction(G_getActionSequence({action11, action12}))
    end

    local function showRibbonEff()
        ribbonSp:setVisible(true)
        local ribbon01 = G_getImageSequenceAnimate("mecha_m3_action_ribbon", 0, 9, 0.1)
        local ribbon02 = G_getImageSequenceAnimate("mecha_m3_action_ribbon", 0, 9, 0.1)
        local ribbon03 = G_getImageSequenceAnimate("mecha_m3_action_ribbon", 0, 9, 0.1)
        local ribbon04 = G_getImageSequenceAnimate("mecha_m3_action_ribbon", 0, 9, 0.1)
        -- 结束回到待机动画2
        ribbonSp:runAction(G_getActionSequence({ribbon01, ribbon02, ribbon03, ribbon04, CCCallFunc:create(showIdle2)}))
    end

    local function showWeaponMoveEff()
        weaponMoveSp:setVisible(true)

        local weaponMove = G_getImageSequenceAnimate("mecha_m3_action_weapon", 0, 9, 0.1)
        local function stopFunc()
            weaponMoveSp:setVisible(false)

            -- 武器静帧
            weaponStopSp:setVisible(true)
            -- 武器静帧特效
            for i = 1, 3, 1 do
                stopEffSpArr[i]:setVisible(true)

                -- 6个循环
                local stop01 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)
                local stop02 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)
                local stop03 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)
                local stop04 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)
                local stop05 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)
                local stop06 = G_getImageSequenceAnimate("mecha_m3_action_weaponLight", 0, 4, 0.1)

                stopEffSpArr[i]:runAction(G_getActionSequence({stop01, stop02, stop03, stop04, stop05, stop06}))
            end
        end
        weaponMoveSp:runAction(G_getActionSequence({weaponMove, CCCallFunc:create(stopFunc)}))
    end

    local function hideIdleBody()
        handSp:setVisible(false)
        mechaSp:setOpacity(0)
        -- 攻击身体特效展示
        fightBody:setVisible(true)

        local fightBodyArr = {}
        local attBody1 = G_getImageSequenceAnimate("mecha_m3_action_bodyFight", 0, 4, 0.1)
        local attBody2 = G_getImageSequenceAnimate("mecha_m3_action_bodyFight", 4, 4, 0.5)
        table.insert(fightBodyArr, attBody1)
        table.insert(fightBodyArr, attBody2)
        -- 0.2秒间隔的随机位移和缩放
        local beginPos = ccp(G_getW(mechaSp)/2+2, G_getH(mechaSp)/2)
        for i = 1, 11, 1 do
            local acSpawn = G_getActionSpawn({CCMoveTo:create(0.2, ccp(math.random(beginPos.x, beginPos.x+5), math.random(beginPos.y, beginPos.y+5))), CCScaleTo:create(0.2, math.random(1, 1.05))})
            table.insert(fightBodyArr, acSpawn)
        end
        -- 回到正常大小和位置
        local function resetBody()
            fightBody:setScale(1)
            fightBody:setPosition(beginPos)
        end

        -- 倒放攻击身体动画
        local acArr_body=CCArray:create()
        for kk=4, 0, -1 do
            local nameStr = "mecha_m3_action_bodyFight"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            acArr_body:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(acArr_body)
        animation:setDelayPerUnit(0.1)
        local attBody3 = CCAnimate:create(animation)
        table.insert(fightBodyArr, attBody3)
        fightBody:runAction(G_getActionSequence(fightBodyArr))

        -- 武器动画
        showWeaponMoveEff()

        -- 攻击武器特效
        showWeaponEff()

        -- 攻击飘带动画
        showRibbonEff()
    end

    -- 攻击武器动画
    local function showAttack()
        handFade(false, hideIdleBody)
    end

    local seq = G_getActionSequence({action01,action02,CCCallFunc:create(showAttack),action03,action04})
    mechaSp:runAction(CCRepeatForever:create(seq))
end

function mechaVoApi:bodyAction_m4(mechaSp)
    local time = 0.15

    local glowSp1 = G_addSp(mechaSp, getCenterPoint(mechaSp), "mecha_m4_action_fire1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    glowSp1:setVisible(false)
    G_setBlendFunc(glowSp1, GL_SRC_ALPHA, GL_ONE)

    local function showEffect(sp,pic,num,per)
        if G_isNull(sp) then
            do return end
        end
        local action = G_getImageSequenceAnimate(pic, 1, num, per or time)
        local function cbFunc()
            if G_isNull(sp) then
                do return end
            end
            sp:setVisible(false)
        end
        local cb = CCCallFunc:create(cbFunc)
        sp:setVisible(true)
        sp:runAction(G_getActionSequence({action,cb}))
    end
    -- 开火特效
    local function func1()
        showEffect(eyeEffctSp,"mecha_m4_action_fire",6)
    end
    local cb1 = CCCallFunc:create(func1)
    local action1 = G_getImageSequenceAnimate("mecha_m4_action", 1, 10, time)
    local action2 = G_getImageSequenceAnimate("mecha_m4_action_attack", 1, 6, time)
    local action3 = G_getImageSequenceAnimate("mecha_m4_action_attack", 7, 10, time)
    local action4 = G_getImageSequenceAnimate("mecha_m4_action", 1, 10, time)
    local action5 = G_getImageSequenceAnimate("mecha_m4_action", 1, 10, time)
    local seq = G_getActionSequence({action1,action2,cb1,action3,action4,action5})
    mechaSp:runAction(CCRepeatForever:create(seq))
end

function mechaVoApi:bodyAction_m5(mechaSp)
    mechaSp:setOpacity(0)
    G_addOneEff(mechaSp, ccp(320, G_getH(mechaSp)/2), 11, "mecha_m5_glow", {startIdx=1,delay=0.2, childNum=2, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    G_addOneEff(mechaSp, ccp(320, G_getH(mechaSp)/2), 11, "mecha_m5_action", {startIdx=1,delay=0.2, childNum=3, isblend=false, anchorCcp=ccp(0.5, 0.5)})
end

function mechaVoApi:bodyAction_m6(mechaSp)
    -- mechaSp:setOpacity(0)
    local time = 0.13
    local action1 = G_getImageSequenceAnimate("mecha_m6_action_attack", 1, 13, time)
    local action2 = G_getImageSequenceAnimate("mecha_m6_action_fire", 1, 13, time)
    local action3 = G_getImageSequenceAnimate("mecha_m6_action_attack", 1, 13, time)
    local seq = G_getActionSequence({action1,action2,action3})
    mechaSp:runAction(CCRepeatForever:create(seq))
end

function mechaVoApi:getAllFightMecha()
    local cfg = self:getCfg("mechaMakeList")
    local bRet = {}
    -- 先挑可上阵
    for k,v in pairs(cfg) do
        if self:getMechaStatus(k) == 1 then
            table.insert(bRet, k)
        end
    end
    -- 再挑已出征的
    for k,v in pairs(cfg) do
        if self:getMechaStatus(k) == 3 then
            table.insert(bRet, k)
        end
    end
    -- 再加入未解锁的
    for k,v in pairs(cfg) do
        if self:getMechaStatus(k) == 2 then
            table.insert(bRet, k)
        end
    end
    return bRet
end

-- 获取可以上阵的机甲id列表
function mechaVoApi:getCanFightMecha()
    local cfg = self:getCfg("mechaMakeList")
    local bRet = {}
    for k,v in pairs(cfg) do
        if self:getMechaStatus(k) == 1 then
            table.insert(bRet, k)
        end
    end
    return bRet
end

function mechaVoApi:checkMechaCanDisplayBuild(mechaId)
    if self:getMechaUnlockPartNum(mechaId) >= self:getCfg("showUnlock") then
        return true
    else
        return false
    end
end

function mechaVoApi:refreshBuildShowMecha()
    local obj = buildings:getBaseBuildingObject(122)
    if obj and obj.refreshMechaShow then
        obj:refreshMechaShow()
    end
end

function mechaVoApi:loadBodyMechaImage(mechaId)
    if mechaId == "m1" then
        G_ap("public/mecha/mechaImage_body1")
        G_ap("public/mecha/mechaImage_body2")
        G_ap("public/mecha/mechaImage_bodyEff_m1")
    elseif mechaId == "m2" then
        G_ap("public/mecha/mechaImage_body3")
        G_ap("public/mecha/mechaImage_body4")
    elseif mechaId == "m3" then
        G_ap("public/mecha/mechaImage_body5")
        G_ap("public/mecha/mechaImage_body6")
    elseif mechaId == "m4" then
        G_ap("public/mecha/mechaImage_body7")
        G_ap("public/mecha/mechaImage_body8")
    elseif mechaId == "m5" then
        G_ap("public/mecha/mechaImage_body9")
    elseif mechaId == "m6" then
        G_ap("public/mecha/mechaImage_body10")
        G_ap("public/mecha/mechaImage_body11")
        G_ap("public/mecha/mechaImage_body12")
        G_ap("public/mecha/mechaImage_body13")
    end
end

function mechaVoApi:removeBodyMechaImage(mechaId)
    if mechaId == "m1" then
        G_rp("public/mecha/mechaImage_body1")
        G_rp("public/mecha/mechaImage_body2")
        G_rp("public/mecha/mechaImage_bodyEff_m1")
    elseif mechaId == "m2" then
        G_rp("public/mecha/mechaImage_body3")
        G_rp("public/mecha/mechaImage_body4")
    elseif mechaId == "m3" then
        G_rp("public/mecha/mechaImage_body5")
        G_rp("public/mecha/mechaImage_body6")
    elseif mechaId == "m4" then
        G_rp("public/mecha/mechaImage_body7")
        G_rp("public/mecha/mechaImage_body8")
    elseif mechaId == "m5" then
        G_rp("public/mecha/mechaImage_body9")
    elseif mechaId == "m6" then
        G_rp("public/mecha/mechaImage_body10")
        G_rp("public/mecha/mechaImage_body11")
        G_rp("public/mecha/mechaImage_body12")
        G_rp("public/mecha/mechaImage_body13")
    end
end

function mechaVoApi:loadBattleMechaImage(mechaInfo)
    if mechaInfo then
        G_ap("public/mecha/fight/mecha_battle")
        for k,v in pairs(mechaInfo) do
            local mechaId = v[1]
            if mechaId then
                local area = 3 - k
                if mechaId=="m6" then
                    G_ap("public/mecha/fight/mecha_battle_m6_"..area.."a")
                    G_ap("public/mecha/fight/mecha_battle_m6_"..area.."b")
                    G_ap("public/mecha/fight/mecha_battle_m6_fire1")
                    G_ap("public/mecha/fight/mecha_battle_m1_fire2")
                else
                    G_ap("public/mecha/fight/mecha_battle_"..mechaId.."_"..area)
                    G_ap("public/mecha/fight/mecha_battle_"..mechaId.."_fire1")
                    G_ap("public/mecha/fight/mecha_battle_"..mechaId.."_fire2")
                    if mechaId == "m3" or mechaId == "m4" or mechaId == "m5" then
                        G_ap("public/mecha/fight/mecha_battle_m1_fire2") -- 一个暴击的技能
                    end
                end
            end
        end
    end
end

function mechaVoApi:removeBattleMechaImage(mechaInfo)
    if mechaInfo then
        G_rp("public/mecha/fight/mecha_battle")
        for k,v in pairs(mechaInfo) do
            local mechaId = v[1]
            if mechaId then
                local area = 3 - k
                if mechaId=="m6" then
                    G_rp("public/mecha/fight/mecha_battle_m6_"..area.."a")
                    G_rp("public/mecha/fight/mecha_battle_m6_"..area.."b")
                    G_rp("public/mecha/fight/mecha_battle_m6_fire1")
                    G_rp("public/mecha/fight/mecha_battle_m1_fire2")
                else
                    G_rp("public/mecha/fight/mecha_battle_"..mechaId.."_"..area)
                    G_rp("public/mecha/fight/mecha_battle_"..mechaId.."_fire1")
                    G_rp("public/mecha/fight/mecha_battle_"..mechaId.."_fire2")
                    if mechaId == "m3" or mechaId == "m4" or mechaId == "m5" then
                        G_rp("public/mecha/fight/mecha_battle_m1_fire2") -- 一个暴击的技能
                    end
                end
            end
        end
    end
end

function mechaVoApi:getMechaFramentList()
    local tmp = self:getStorePropList(nil, true)
    local bRet = {}
    for k,v in pairs(tmp) do
        if v.eType == "mf" then
            table.insert(bRet, v)
        end
    end
    return bRet
end

-- 模块中某道具的配置
function mechaVoApi:getPropCfg(propKey)
    if propKey then
        return self:getCfg("propList")[propKey]
    else
        return self:getCfg("propList")
    end
end

-- 控制室计算所选碎片获取经验总数
function mechaVoApi:computeFragmentExp(tb)
    local exp = 0
    for k,v in pairs(tb) do
        local cfg = self:getCfg("propList")[k]
        exp = exp + cfg.exp * v
    end
    return exp
end

function mechaVoApi:checkPartCanCompose(mechaId, mp)
    local cfg = self:getCfg("mechaMakeList")[mechaId][mp]
    local needItem = FormatItem(cfg.make)[1]
    local ownNum = self:getPartPropNum(mechaId,mp)
    return ownNum >= needItem.num
end

function mechaVoApi:checkHasPartCanCompose()
    local cfg = self:getCfg("mechaMakeList")
    for k,v in pairs(cfg) do
        for kk,vv in pairs(v) do
            if self:checkPartUnlock(k, vv.mp) == false and self:checkPartCanCompose(k, vv.mp) then
                return true, k
            end
        end
    end
    return false
end

-- 获取战力引导的系数
function mechaVoApi:getPowerClassPercent(idx)
    local percent, num = 0, 0
    if idx == 1 then -- 机甲组装
        local cfg = self:getCfg("mechaMakeList")
        local total = 0
        local score = 0
        for mechaId, v in pairs(cfg) do
            local n1 = self:getMechaUnlockPartNum(mechaId)
            local n2 = SizeOfTable(v)
            score = score + n1
            total = total + n2
            num = total - score
        end
        if total > 0 then
            percent = score / total
        end
    elseif idx == 2 then -- 机甲等级
        local cfg = self:getCfg("mechaLevel")
        local total = 0
        local score = 0
        for mechaId, v in pairs(cfg) do
            local l1 = self:getMechaLv(mechaId)
            local l2 = SizeOfTable(v)
            score = score + l1
            total = total + l2
            num = total - score
        end
        if total > 0 then
            percent = score / total
        end
    elseif idx == 3 then -- 所有机甲装配橙色芯片
        local cfg = self:getCfg("mechaBase")
        local total = 0
        local score = 0
        for mechaId, v in pairs(cfg) do
            local planId = self:getMechaEquipPlan(mechaId)
            if planId then
                for pos = 1, 4, 1 do
                    total = total + 1
                    local id = self:getCpuInfoByPlanId(planId, pos)
                    if id then
                        local cardVo = self:getCardList(id)
                        if cardVo and cardVo:getColor() >= 4 then
                            score = score + 1
                        end
                    end
                end
            else
                total = total + 4
            end
        end
        if total > 0 then
            percent = score / total
        end
        num = total - score
    elseif idx == 4 then -- 所有部位强化完成
        local mechaList = self:getCfg("mechaBase")
        local total = 0
        local score = 0
        for mechaId, v in pairs(mechaList) do
            local mpList = self:getPartUpCfg(mechaId)
            for mp, vv in pairs(mpList) do
                total = total + 100
                local s = self:getPartUpPercent(mechaId, mp)
                score = score + s
                if s < 100 then
                    num = num + 1
                end
            end
        end
        percent = score / total
    elseif idx == 5 then -- 所有天赋满级
        local deviceList = self:getCfg("control")
        local deviceMaxLv = self:getCfg("controlMaxLv")
        local total = (#deviceList) * deviceMaxLv 
        local score = 0
        for deviceId, v in pairs(deviceList) do
            local lv = self:getDeviceLv(deviceId)
            score = score + lv
            if lv < deviceMaxLv then
                num = num + 1
            end
        end
        percent = score / total
    end
    return percent, num
end

function mechaVoApi:getTalentCfg(mechaId, tid, lv)
    return self:getCfg("mechaTalent")[mechaId][tid][lv or self:getTalentSkillLv(tid)]
end

function mechaVoApi:getTalentSkillLv(tid)
    return self:getDeviceLv(tid)
end

function mechaVoApi:getTalentSkillNameStr(mechaId, tid)
    local mid = tonumber(RemoveFirstChar(mechaId))
    return getlocal("mecha_talent_skillName_"..mid.."0"..tid)
end

function mechaVoApi:getTalentSkillDescStr(mechaId, tid)
    local lv = self:getTalentSkillLv(tid)
    local cfg = self:getTalentCfg(mechaId, tid, lv)
    if cfg == nil and lv == 0 then
        cfg = self:getTalentCfg(mechaId, tid, lv + 1)
    end
    local bRet = ""
    local params = {}
    for k,v in pairs(cfg.values) do
        local valueStr = lv == 0 and 0 or v
        if cfg.paramType[k] == 1 and lv ~= 0 then
            valueStr = valueStr * 100 .. "%%"
        end
        table.insert(params, valueStr)
    end
    bRet = getlocal("mecha_talent_skillDesc_"..cfg.type,params)
    return bRet
end

function mechaVoApi:getTalentSkillNextDescStr(mechaId, tid)
    local nextLv = self:getTalentSkillLv(tid) + 1
    local cfg = self:getTalentCfg(mechaId, tid, nextLv)
    local bRet = ""
    if cfg then
        bRet = getlocal("mecha_talent_skillNextDesc")
        local params = {}
        for k,v in pairs(cfg.values) do
            local valueStr = v
            if cfg.paramType[k] == 1 then
                valueStr = valueStr * 100 .. "%%"
            end
            table.insert(params, valueStr)
        end
        bRet = bRet .. getlocal("mecha_talent_skillNextDesc_"..cfg.type, params)
    end
    return bRet
end

function mechaVoApi:getTalentSkillPower(mechaId, tid)
    local bRet = 0
    local cfg = self:getTalentCfg(mechaId, tid)
    if cfg then
        bRet = cfg.strength
    end
    return bRet
end

function mechaVoApi:getTalentPowerTotal(mechaId)
    local bRet = 0
    for tid, v in pairs(self:getCfg("mechaTalent")[mechaId]) do
        local cfg = v[self:getDeviceLv(tid)]
        if cfg then
            bRet = bRet + cfg.strength
        end
    end
    return bRet
end

function mechaVoApi:getTalentSkillBuffList(mechaId, tid, buffIdx)
    local bRet = {}
    local cfg = self:getCfg("mechaTalent")[mechaId][tid]
    for k,v in pairs(cfg) do
        if v.talent2 ~= nil then
            table.insert(bRet,v.talent2)
        end
    end
    if buffIdx then
        return bRet[buffIdx]
    else
        return bRet
    end
end

function mechaVoApi:checkTalentSkillBuffActive(mechaId, tid, buffIdx)
    local buffKey = self:getTalentSkillBuffList(mechaId, tid, buffIdx)
    local cfg = self:getCfg("mechaTalent2")[buffKey]
    if cfg then
        if self:getTalentSkillLv(tid) >= cfg.levelNeed then
            return true, cfg.levelNeed
        else
            return false, cfg.levelNeed
        end
    end
    return false, 0
end

function mechaVoApi:getTalentSkillBuffDesc(mechaId, tid, buffIdx)
    local buffKey = self:getTalentSkillBuffList(mechaId, tid, buffIdx)
    local cfg = self:getCfg("mechaTalent2")[buffKey]
    local bRet = ""
    local params = {}
    for k,v in pairs(cfg.values) do
        local valueStr = v
        if cfg.valueTypes[k] == 1 then
            valueStr = valueStr * 100 .. "%%"
        elseif cfg.valueTypes[k] == 3 then
            valueStr = getlocal("property_"..valueStr)
        end
        table.insert(params, valueStr)
    end
    bRet = getlocal("mecha_talent_skillBuffDesc_"..cfg.type,params)
    return bRet
end

function mechaVoApi:getMechaKeZhiValue(mechaId)
    local spType = self:getMechaSpType(mechaId)
    local keZhiSpType = spType - 1
    if keZhiSpType < 1 then
        keZhiSpType = 5
    end
    return self:getCfg("restraintList")[spType][keZhiSpType]
end

-- 获取天赋增加的协同攻击
function mechaVoApi:getTalentAddCoopRate(mechaId)
    local bRet = 0
    local cfg = self:getCfg("mechaTalent")[mechaId]
    for k, v in pairs(cfg) do
        -- 104天赋类型增加协同攻击
        if v[1].type == 104 then
            local lv = self:getTalentSkillLv(v[1].talent)
            if v[lv] and v[lv].values[1] then
                bRet = v[lv].values[1]
            end
        end
    end
    return bRet
end

local attKeyMap = {"hprate","spValue","dmgrate","coopRate"}
function mechaVoApi:formatMechaAttr(data)
    local bRet = {}
    if data["hprate"] then
        bRet[1] = data["hprate"]
    end
    if data["spValue"] then
        bRet[2] = data["spValue"]
    end
    if data["dmgrate"] then
        bRet[3] = data["dmgrate"]
    end
    if data["coopRate"] then
        bRet[4] = data["coopRate"]
    end
    for k,v in pairs(bRet) do
        bRet[k] = self:formatUpgradeAtt(v,attKeyMap[k])
    end
    return bRet
end

function mechaVoApi:getMechaAttrValueStr(mechaId)
    local bRet = {}

    -- 机甲升级属性
    local upgradeHp = self:getMechaUpgradeAttValue(mechaId, "hprate")
    local upgradeDmg = self:getMechaUpgradeAttValue(mechaId, "dmgrate")
    local upgradeSp = self:getMechaUpgradeAttValue(mechaId, "spValue")
    -- 协同攻击系数
    local coopRateValue = self:getCfg("coopRate") + self:getCfg("coopRateList")[mechaId].coopRate
    -- 部位强化属性
    local partUpAtt = self:getPartUpAddAttr(mechaId)
    -- 天赋104增加协同攻击
    local talentCoopRate = self:getTalentAddCoopRate(mechaId)

    bRet["hprate"] = upgradeHp + partUpAtt["hprate"]
    bRet["dmgrate"] = upgradeDmg + partUpAtt["dmgrate"]
    bRet["spValue"] = upgradeSp + partUpAtt["spValue"]
    bRet["coopRate"] = coopRateValue + talentCoopRate

    bRet = self:formatMechaAttr(bRet)

    return bRet
end

function mechaVoApi:getMechaSpType(mechaId)
    return self:getCfg("mechaBase")[mechaId].spType
end

function mechaVoApi:getPartUpCfg(mechaId, mp)
    local cfg = self:getCfg("mechaPart")
    if mp then
        return cfg[mechaId][mp]
    else
        return cfg[mechaId]
    end
end

function mechaVoApi:getPartUpSkillList(mechaId, idx)
    local list = {}
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo then
        for mp=1,5,1 do
            local skillKey = mechaVo:getPartSkillKey(mp)
            if skillKey then
                list[mp] = skillKey
            end
        end
    end
    if idx then
        return list[idx]
    else
        return list
    end
end

function mechaVoApi:getPartUpSkillIconPic(skillKey)
    local skillCfg = self:getCfg("skillList")[skillKey]
    if skillCfg.skillPic then
        return "mecha_skillIcon_"..skillCfg.skillPic..".png"
    else
        return "mecha_skillIcon_"..skillKey..".png"
    end
end

function mechaVoApi:getPartUpSkillName(skillKey)
    return getlocal("mecha_partUp_skillName_"..skillKey)
end

function mechaVoApi:getPartUpSkillDesc(skillKey)
    local descStr = ""
    local skillCfg = self:getCfg("skillList")[skillKey]
    if skillCfg then
        if skillCfg.values then
            local params = {}
            for k,v in pairs(skillCfg.values) do
                local str = nil
                if skillCfg.valueTypes[k] == 1 then -- 百分比
                    str = (v * 100) .. "%%"
                elseif skillCfg.valueTypes[k] == 2 then -- 数值型
                    str = v
                elseif skillCfg.valueTypes[k] == 3 then -- 战舰类型（1/2/4/8/0=战列舰/潜艇/护卫舰/航母/全体）
                    str = v == 0 and getlocal("mecha_partUp_skillDesc_paramType3") or getlocal("alienArms_ship_name"..v)
                elseif skillCfg.valueTypes[k] == 4 then -- 攻击目标（1/2/3/4=单个战舰/前或后排战舰/全体战舰/机甲）
                    str = getlocal("mecha_partUp_skillDesc_paramType"..v)
                elseif skillCfg.valueTypes[k] == 5 then -- 属性类型
                    str = getlocal("property_"..v)
                end
                params[k] = str
            end
            descStr = getlocal("mecha_partUp_skillDesc_"..skillCfg.type,params)
        else
            descStr = getlocal("mecha_partUp_skillDesc_"..skillCfg.type)
        end
    end
    return descStr
end

function mechaVoApi:checkPartUpIsGrade(mechaId,mp)
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo then
        return mechaVo:checkIsGrade(mp)
    end
end

-- 机甲部位是否可以进阶
function mechaVoApi:checkPartUpCanGrade(mechaId,mp)
    if self:checkPartUpIsGrade(mechaId,mp) == true then
        return false
    end
    for i=1,4 do
        if self:checkPartUpDirectLvMax(mechaId,mp,i) == false then
            return false
        end
    end
    return true
end

function mechaVoApi:getPartUpDirectLv(mechaId,mp,direct)
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo then
        return mechaVo:getPartDirectLv(mp,direct)
    else
        return 0
    end
end

function mechaVoApi:getPartUpDirectMaxLv(mechaId,mp,direct)
    local cfg = self:getPartUpDirectCfg(mechaId,mp,direct)
    return #cfg
end

function mechaVoApi:checkPartUpDirectLvMax(mechaId,mp,direct)
    if self:getPartUpDirectLv(mechaId,mp,direct) >= self:getPartUpDirectMaxLv(mechaId,mp,direct) then
        return true
    else
        return false
    end
end

function mechaVoApi:getPartUpDirectCfg(mechaId,mp,direct)
    return self:getPartUpCfg(mechaId, mp)[direct]
end

-- 获取部件方向升级需要的道具
function mechaVoApi:getPartUpDirectCost(mechaId,mp,direct,lv)
    local cfg = self:getPartUpDirectCfg(mechaId,mp,direct)[lv]
    return FormatItem(cfg.cost, nil, true)
end

function mechaVoApi:getPartUpAdvanceCfg(mechaId,pageIdx,key)
    local cfg = self:getCfg("partAdvance")[mechaId][pageIdx]
    if key then
        return cfg[key]
    end
    return cfg
end

-- 获取部件进阶需要的道具
function mechaVoApi:getPartUpAdvanceCost(mechaId,mp)
    local curPage = self:getMechaCompletePartUp(mechaId)
    local cfg = self:getPartUpAdvanceCfg(mechaId,curPage + 1)
    return FormatItem(cfg.upCost, nil, true)
end

function mechaVoApi:getPartUpDirectPercent(mechaId,mp,direct)
    return (self:getPartUpDirectLv(mechaId,mp,direct) / self:getPartUpDirectMaxLv(mechaId,mp,direct)) * 100
end

function mechaVoApi:getPartUpPercent(mechaId,mp)
    local allCur = 0
    local allMax = 0
    for direct=1,4,1 do
        allCur = allCur + self:getPartUpDirectLv(mechaId,mp,direct)
        allMax = allMax + self:getPartUpDirectMaxLv(mechaId,mp,direct)
    end
    -- 四个方向占80%  进阶占20%
    local bRet = (allCur/allMax) * 80 + (self:checkPartUpIsGrade(mechaId,mp) == true and 20 or 0)
    return bRet
end

function mechaVoApi:checkCanResetSkill(mechaId)
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo then
        for i=1,5,1 do
            if mechaVo:getPartSkillKey(i) ~= nil then
                return true
            end
        end
    end
    return false
end

-- 检查技能页是否已经解锁（需要进阶的部件数大于等于页idx）
function mechaVoApi:checkPartUpSkillPageUnlock(mechaId,pageIdx)
    -- 当前完成的部位数量小于页数，不可选择
    local num = self:getMechaCompletePartUp(mechaId)
    if num < pageIdx then 
        return false, num
    end
    return true
end

function mechaVoApi:checkPartUpCanSelectSkill(mechaId,pageIdx)
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo == nil then
        return false, 1
    end
    -- 当前完成的部位数量小于页数，不可选择
    local flag, num = self:checkPartUpSkillPageUnlock(mechaId,pageIdx)
    if flag == false then 
        return false, 1, pageIdx - num
    end
    -- 此页已经选择了技能
    if mechaVo:getPartSkillKey(pageIdx) ~= nil then
        return false, 2
    end
    return true, 0
end

-- 当前是否有未选择的技能
function mechaVoApi:checkPartUpSkillHas(mechaId)
    for pageIdx=1,5,1 do
        if self:checkPartUpCanSelectSkill(mechaId,pageIdx) == true then
            return true
        end
    end
    return false
end

function mechaVoApi:checkPartUpSkillIsActive(mechaId,skillKey)
    local mechaVo = self:getMechaList(mechaId)
    if mechaVo == nil then
        return false
    end
    for i=1,5,1 do
        if G_checkIsSameString(mechaVo:getPartSkillKey(i), skillKey) == true then
            return true
        end 
    end
    return false
end

function mechaVoApi:getPartUpAddAttr(mechaId)
    local cfg = self:getPartUpCfg(mechaId)
    local bRet = {hprate=0,dmgrate=0,spValue=0,first=0,add=0}
    for mp, v in pairs(cfg) do
        for direct, vv in pairs(v) do
            local directCfg = vv[self:getPartUpDirectLv(mechaId,mp,direct)]
            if directCfg then
                for key, value in pairs(directCfg.attr1) do
                    bRet[key] = bRet[key] + value
                end
            end
        end
        local advCfg = self:getPartUpAdvanceCfg(mechaId,mp,"attr")
        for key, value in pairs(advCfg) do
            bRet[key] = bRet[key] + value
        end
    end
    return bRet
end

function mechaVoApi:getPartUpAdvanceAddAttr(mechaId)
    local cfg = self:getPartUpCfg(mechaId)
    local bRet = {first=0,add=0}
    for mp, v in pairs(cfg) do
        if self:checkPartUpIsGrade(mechaId,mp) == true then
            local advCfg = self:getPartUpAdvanceCfg(mechaId,mp,"attr")
            for key, value in pairs(advCfg) do
                bRet[key] = bRet[key] + value
            end
        end
    end
    return bRet
end

function mechaVoApi:getPartUpAttKeyName(key,mechaId)
    if key == "dmgrate" then
        return getlocal("mecha_attrShow_str3")
    elseif key == "hprate" then
        return getlocal("mecha_attrShow_str1")
    elseif key == "spValue" then
        return getlocal("mecha_upgrade_attackType"..self:getMechaSpType(mechaId))
    end
end

-- 检测某个部位是否可以强化
function mechaVoApi:checkPartUpCanUpgradeOfPart(mechaId,mp)
    if self:checkPartUnlock(mechaId,mp) == false then
        return false
    end
    if self:checkPartUpIsGrade(mechaId,mp) == true then
        return false
    end
    local allDirectMaxFlag = true 
    for direct = 1, 4, 1 do
        if self:checkPartUpDirectLvMax(mechaId, mp, direct) == false then
            allDirectMaxFlag = false
            local directLv = self:getPartUpDirectLv(mechaId, mp, direct)
            if directLv == 0 then
                directLv = 1
            else
                directLv = directLv + 1 -- 取下一级的配置
            end
            local needCost = self:getPartUpDirectCost(mechaId, mp, direct, directLv)
            local flag = true
            for k,v in pairs(needCost) do
                if self:getStorePropList(v.key) < v.num then
                    flag = false
                    do break end
                end
            end
            if flag == true then
                return true
            end
        end
    end
    if allDirectMaxFlag == true and self:checkPartUpIsGrade(mechaId, mp) == false then -- 所有方向都满级，判断进阶道具是否够
        local needCost = self:getPartUpAdvanceCost(mechaId, mp)
        local flag = true
        for k,v in pairs(needCost) do
            if self:getStorePropList(v.key) < v.num then
                flag = false
                do break end
            end
        end
        if flag == true then
            return true
        end
    end
    return false
end

-- 当前是否有部位可以升级或进阶
function mechaVoApi:checkPartUpCanUpgrade(mechaId)
    if self:getMechaUnlockPartNum(mechaId) >= self:getCfg("partUnlock") then
        for mp=1, 5, 1 do
            if self:checkPartUpCanUpgradeOfPart(mechaId,mp) == true then
                return true
            end
        end
    end
    return false
end

-- 获取部位强化某个部位的状态
function mechaVoApi:getPartUpStatus(mechaId,mp)
    if self:checkPartUnlock(mechaId, mp) == false then
        return 0 -- 该部位未组装,未解锁部位强化
    end
    if self:checkPartUpIsGrade(mechaId,mp) == true then
        return 2 -- 已完成部位强化
    end
    return 1 -- 可强化
end

-- 获取某个部位的某个方向的强度
function mechaVoApi:getPartUpPowerOfDirect(mechaId,mp,direct,lv)
    local level = lv or self:getPartUpDirectLv(mechaId,mp,direct)
    local cfg = self:getPartUpDirectCfg(mechaId,mp,direct)[level]
    if cfg then
        return cfg.strength
    end
    return 0
end

-- 获取某个部位的强度
function mechaVoApi:getPartUpPowerOfPart(mechaId,mp)
    local bRet = 0
    local directList = self:getPartUpCfg(mechaId,mp)
    for direct, v in pairs(directList) do
        bRet = bRet + self:getPartUpPowerOfDirect(mechaId,mp,direct)
    end
    return bRet
end

-- 获取此机甲在部位进阶模块的总强度
function mechaVoApi:getPartUpPowerTotal(mechaId)
    local bRet = 0
    local mpList = self:getPartUpCfg(mechaId)
    -- 所有部位方向强度
    for mp, v in pairs(mpList) do
        bRet = bRet + self:getPartUpPowerOfPart(mechaId,mp)
    end
    -- 当前进阶部位的强度
    local gradeNum = self:getMechaCompletePartUp(mechaId)
    for i = 1, gradeNum, 1 do
        bRet = bRet + self:getPartUpAdvanceCfg(mechaId,i,"strength")
    end
    return bRet
end

-- 当前完成了几个部位的强化，用于取部位进阶配置
function mechaVoApi:getMechaCompletePartUp(mechaId)
    local num = 0
    for mp=1, 5, 1 do
        if self:getPartUpStatus(mechaId, mp) == 2 then
            num = num + 1
        end
    end
    return num
end

-- 通过页数（组数）获取机甲装备的技能key
function mechaVoApi:getMechaSkillByPage(mechaId,pageIdx)
    if self.mechaSkillList and self.mechaSkillList[mechaId] and self.mechaSkillList[mechaId][pageIdx] then
        if self.mechaSkillList[mechaId][pageIdx] ~= 0 then
            return self.mechaSkillList[mechaId][pageIdx]
        end
    end
end

-- 获取机甲增加的带兵量
function mechaVoApi:getMechaAddTroopNum(mechaId)
    local addNum = 0
    if mechaId and mechaId ~= "" then
        -- 部位强化增加的带兵量
        local att = mechaVoApi:getPartUpAdvanceAddAttr(mechaId)
        addNum = att.add

        -- 机甲芯片携带的程式增加的带兵量
        if self:checkPrSwitchOpen() == true and self:getProAtt(mechaId, "add") then
            addNum = addNum + self:getProAtt(mechaId, "add")
        end
    end
    return addNum
end

-------------------------- 芯片改造相关 --------------------------
-- 芯片改造开关开了没
function mechaVoApi:checkPrSwitchOpen()
    return G_checkSwitchOpen("mechaChipSwitch")
end

-- 某个机甲装配的芯片方案中程式生效的相关属性
function mechaVoApi:getProAtt(mechaId, key)
    local attTb = {}
    local planId = mechaVoApi:getMechaEquipPlan(mechaId)
    if self:checkPrSwitchOpen() == true and planId then
        for pos = 1, 4, 1 do -- 四个位置
            local id = self:getCpuInfoByPlanId(planId, pos)
            if id then
                local cardVo = self:getCardList(id)
                if cardVo then
                    local equipPr = cardVo:getOtherParam("equipedPr") 
                    if equipPr and equipPr ~= "" then
                        local prCfg = self:getPrCfg(equipPr) -- 程式生效的属性
                        local attrType = prCfg.attrType
                        local attValue = prCfg.value
                        if attTb[attrType] == nil then
                            attTb[attrType] = attValue
                        else
                            attTb[attrType] = attTb[attrType] + attValue
                        end
                    end
                end
            end
        end
    end

    if key then
        return attTb[key]
    else
        return attTb
    end 
end

-- 程式配置
function mechaVoApi:getPrCfg(prKey)
    local prList = self:getCfg("programList")
    if prKey then
        return prList[prKey]
    else
        return prList
    end
end

-- 芯片名字
function mechaVoApi:getPrShowInfo(prKey)
    local prCfg = self:getPrCfg(prKey)
    local showInfo
    if prCfg then
        local iconIndex = prCfg.icon
        local iconStr = "mechaCR_icon"..iconIndex..".png"
        local name = getlocal("mechaCR_prName_"..iconIndex)
        local paramValue = prCfg.value
        if prCfg.valueType == 1 then
            paramValue = prCfg.value * 100
        end
        local desc = getlocal("mechaCR_prDesc_"..iconIndex, {paramValue})
    
        showInfo = {icon=iconStr, name=name, desc=desc, quality=prCfg.quality}
    end
    return showInfo
end

-- 某种程式的剩余数量
function mechaVoApi:getPrLeftCount(prKey)
    local leftCount = 0
    if self.program and self.program[prKey] then
        leftCount = self.program[prKey]
    end
    return leftCount
end

-- 获取某个芯片能装配的所有程式（包括未拥有的） chipId 芯片唯一id
function mechaVoApi:getCanEquipProList(chipId)
    local list = {}
    local canEquipCount = 0 -- 已经拥有的可装配的种类数

    local cardVo = self:getCardList(chipId)
    local cardKey = cardVo:getCid()
    local cardCfg = self:getCardCfg(cardKey)
    local curEquipedPr = cardVo:getOtherParam("equipedPr") -- 当前装配的程式
    local allPr = self:getPrCfg()
    for k, prCfg in pairs(allPr) do
        local ownNum = self:getPrLeftCount(k) -- 拥有数量 不包含已经装配的
        local tempData = {prId=k, cfg=prCfg, count=ownNum, equipFlag = false}
        if prCfg.pos == cardCfg.num and (prCfg.expType == nil or prCfg.expType == cardCfg.core) and (prCfg.quality == cardCfg.quality) then
            if curEquipedPr and curEquipedPr == k then
                tempData.equipFlag = true
            else
                canEquipCount = canEquipCount + 1
            end
            table.insert(list, tempData)
        end
    end

    local function sortFunc(a, b)
        if a and b and a.cfg and b.cfg and a.cfg.index and b.cfg.index then
            return a.cfg.index > b.cfg.index
        end
        return false
    end
    table.sort(list, sortFunc)

    return list, canEquipCount
end

-- 程式图鉴数据 posList 号位 {p1=1, p2=1}； filterColorList 品质 {q1=1, q2=1}
function mechaVoApi:filterPro(posList, colorList)
    local list = {}

    local allPr = self:getPrCfg()
    for k, prCfg in pairs(allPr) do
        local ownNum = self:getPrLeftCount(k) -- 剩余程式数量
        local tempData = {prId=k, cfg=prCfg, count=ownNum}
        local posKey = "p"..prCfg.pos
        local qualityKey = "q"..prCfg.quality
        if next(posList) == nil or posList[posKey] == 1 then -- 位置没限制 || 位置复合筛选条件的
            if next(colorList) == nil then -- 品质没限制
                table.insert(list, tempData)
            elseif colorList[qualityKey] == 1 then -- 品质符合条件的
                table.insert(list, tempData)
            end
        end
    end

    local function sortFunc(a, b)
        if a and b and a.cfg and b.cfg and a.cfg.index and b.cfg.index then
            return a.cfg.index > b.cfg.index
        end
        return false
    end
    table.sort(list, sortFunc)

    return list
end

-- 芯片属性洗练次数上限
function mechaVoApi:getRefineLimit()
    return self:getCfg("purifyLimit")
end

-- 洗练芯片属性需要消耗的道具
function mechaVoApi:getRefineCostProp()
    return FormatItem(self:getCfg("purifyProp"))[1]
end

-- 某芯片分解后可以获得的道具
function mechaVoApi:getTransProp(proId, selNum)
    local proCfg = self:getPrCfg(proId)
    local getItem = FormatItem(proCfg.trans)[1]
    local getNum = getItem.num*selNum
    getItem.num = getNum
    return getItem
end

-- 芯片属性上锁
function mechaVoApi:lockAtt(chipid, lockid, callBack)
    local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if callBack then
				callBack()
			end			
		end
	end
    socketHelper:mechaPr_lockAtt(reqCallback,chipid,lockid)
end

-- 芯片属性替换
function mechaVoApi:changeAtt(chipid, callBack)
    local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if callBack then
				callBack()
			end			
		end
	end
    socketHelper:mechaPr_changeAtt(reqCallback,chipid)
end

-- 芯片属性洗练
function mechaVoApi:refineAtt(chipid, callBack)
    local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if callBack then
				callBack()
			end			
		end
	end
    socketHelper:mechaPr_refineAtt(reqCallback,chipid)
end

-- 芯片程式安装
function mechaVoApi:equipPr(chipid, progid, callBack)
    local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if callBack then
				callBack()
			end			
		end
	end
    socketHelper:mechaPr_equip(reqCallback,chipid,progid)
end

-- 芯片程式分解
function mechaVoApi:destoryPr(proglist, callBack)
    local function reqCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            if callBack then
				callBack()
			end
            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, false, true)
            end
		end
	end
    socketHelper:mechaPr_destory(reqCallback,proglist)
end

-- 程式装配界面 chipid 芯片唯一id
function mechaVoApi:showPrEquipSD(layerNum, chipId, callBack)
    require "luascript/script/game/scene/gamedialog/mecha/mechaPrEquipSD"
	local td = mechaPrEquipSD:new(callBack)
	local titleStr = getlocal("mechaCR_lb_equipTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 630, noTouch=true, chipId=chipId}
	td:init(params)
end

-- 程式图鉴弹板
function mechaVoApi:showProBookSD(layerNum)
    require "luascript/script/game/scene/gamedialog/mecha/mechaProBookSD"
	local td = mechaProBookSD:new(callBack)
	local titleStr = getlocal("mechaCR_lb_proBook")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 540, noTouch=true, chipId=chipId}
	td:init(params)
end

-- 芯片属性洗练弹板
function mechaVoApi:showChipRefineSD(layerNum, chipId, callBack)
    require "luascript/script/game/scene/gamedialog/mecha/mechaChipRefineSD"
	local td = mechaChipRefineSD:new(callBack)
	local titleStr = getlocal("mechaCR_lb_refineTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 707, noTouch=true, chipId=chipId}
	td:init(params)
end

-- 选择程式数量弹板
function mechaVoApi:showProTransSD(layerNum, prId, callBack)
    require("luascript/script/game/scene/gamedialog/mecha/mechaProTransSD")
    local td = mechaProTransSD:new(prId, callBack)
    local params = {layerNum = layerNum, titleStr = getlocal("tender_select_num_title"), width = 540, height = 492, noTouch = true}
    td:init(params)
end

-- 筛选弹板 filterType  2 品质 3 位置
function mechaVoApi:showProFilterSD(layerNum, operateCallBack, filterType, initSelect)
    require "luascript/script/game/scene/gamedialog/mecha/mechaProFilterSD"
    local td = mechaProFilterSD:new()
    local width, height = 400, 405
    if filterType == 2 then
        height = 305
    end
    local initData = {layerNum = layerNum, titleStr = getlocal("mecha_cpu_filter_"..filterType), width = width, height = height, initSelect=initSelect, filterType = filterType, operateCallBack = operateCallBack, bkg="mecha_cardInfoBg.png", bkgRect=CCRect(22, 64, 1, 1)}
    td:init(initData)
end
-------------------------- 芯片改造相关 --------------------------

