require "luascript/script/config/gameconfig/relicCfg"

-- 秘宝系统 api
relicVoApi=
{   
    initTime = nil, -- 是否初始化
    equipList = nil, -- 展示列表
    relicList = nil, -- 秘宝列表
    fragmentList = nil, -- 碎片列表
    propList = nil, -- 道具列表
    taskData = nil, -- 任务数据
    taskList = nil, -- 任务列表（前端格式）
    monthCardData = nil, -- 月卡数据
}

-- 清理数据
function relicVoApi:clear()
    self.initTime = nil
    self.equipList = nil
    self.relicList = nil
    self.fragmentList = nil
    self.propList = nil
    self.taskData = nil
    self.taskList = nil
    self.monthCardData = nil
end

-- 本服数据同步
function relicVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.show then
            self.equipList = data.show
        end

        if data.info then
            self.relicList = data.info
        end

        if data.fragment then
            self.fragmentList = data.fragment
        end

        if data.props then
            self.propList = data.props
        end

        if data.task then
            self.taskData = data.task
            self:initTaskList()
        end

        if data.mc then
            self.monthCardData = data.mc
        end
    end
end

function relicVoApi:getCfg(key)
    if key then
        return relicCfg[key]
    else
        return relicCfg
    end
end

-- 系统开启等级
function relicVoApi:getOpenLv()
    return self:getCfg("openLevel")
end

-- 系统显示等级
function relicVoApi:getBuildShowLv()
    return self:getCfg("showLv")
end

function relicVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

function relicVoApi:checkOpen()
    if G_checkSwitchOpen("relicSwitch") == true and self:checkOpenLv() == true then
        return true
    else
        return false
    end
end

-- 请求初始化数据
function relicVoApi:requestGetData(callBack, flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    if self.initTime == nil or flag == true then
        socketHelper:relicInit(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 修复
function relicVoApi:requestGradeUp(callBack, pid, max)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, false, true)
            end
            if callBack then
                callBack(sData.data.reward)
            end
        end
    end
    socketHelper:relicGradeUp(requestCallBack,pid,max)
end

-- 保养
function relicVoApi:requestLevelUp(callBack, pid, max)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicLevelUp(requestCallBack,pid,max)
end

-- 展示
function relicVoApi:requestDisplay(callBack, pid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicDisplay(requestCallBack,pid)
end

-- 旋涡探宝 刷新任务
function relicVoApi:requestTaskRefresh(callBack, id)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicTaskRefresh(requestCallBack,id)
end

-- 旋涡探宝 任务派遣
function relicVoApi:requestTaskBegin(callBack, id, hids)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicTaskBegin(requestCallBack,id,hids)
end

-- 旋涡探宝 一键派遣
function relicVoApi:requestTaskOneKey(callBack, ids, hids)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicTaskOneKey(requestCallBack,ids,hids)
end

-- 旋涡探宝 任务奖励(领取所有可领的)
function relicVoApi:requestTaskReward(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, false, true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicTaskReward(requestCallBack)
end

-- 旋涡探宝 购买任务上限
function relicVoApi:requestTaskBuyLimit(callBack, num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicTaskBuyLimit(requestCallBack,num)
end

-- 旋涡探宝 进度宝箱奖励
function relicVoApi:requestScheduleReward(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward, false, true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:relicScheduleReward(requestCallBack)
end

-- 旋涡探宝 月卡奖励
function relicVoApi:requestMonthReward(callBack)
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
    socketHelper:relicMonthReward(requestCallBack)
end

-- 主界面
function relicVoApi:showMainDialog(layerNum)
    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 231 then
        otherGuideMgr:toNextStep()
    end
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("relic_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicMainDialog"
        local td=relicMainDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("relic_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestGetData(showDialog, true)
end

-- 秘宝详情小界面
function relicVoApi:showInfoSD(layerNum,parent,relicKey,towerId)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicInfoSD"
        local td = relicInfoSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 890, titleStr = getlocal("relic_infoTitle"), relicKey=relicKey, towerId=towerId}
        td:init(initData)
    end
    showDialog()
end

-- 秘宝修复小界面
function relicVoApi:showGradeUpSD(layerNum,parent,relicKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicGradeUpSD"
        local td = relicGradeUpSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 730, titleStr = getlocal("relic_gradeUpTitle"), relicKey=relicKey}
        td:init(initData)
    end
    showDialog()
end

-- 秘宝保养小界面
function relicVoApi:showLevelUpSD(layerNum,parent,relicKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicLevelUpSD"
        local td = relicLevelUpSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 860, titleStr = getlocal("relic_levelUpTitle"), relicKey=relicKey}
        td:init(initData)
    end
    showDialog()
end

-- 秘宝 恭喜获得小界面
function relicVoApi:showGetSD(layerNum,parent,relicKey,saleFlag)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicGetSD"
        local td = relicGetSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 780, bkg="newUI_bkg6.png", bkgRect=CCRect(13, 13, 2, 2), relicKey=relicKey, saleFlag=saleFlag}
        td:init(initData)
    end
    showDialog()
end

-- 秘宝 所有属性小界面
function relicVoApi:showTotalAttSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicTotalAttSD"
        local td = relicTotalAttSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 600, titleStr = getlocal("skillbuff_overview")}
        td:init(initData)
    end
    showDialog()
end

-- 秘宝 背景文字介绍小界面
function relicVoApi:showBackInfoSD(layerNum,parent,relicKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicBackInfoSD"
        local td = relicBackInfoSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = G_getLS(300,400), titleStr = self:getRelicNameStr(relicKey), wordList=self:getRelicBackInfo(relicKey)}
        td:init(initData)
    end
    showDialog()
end

-- 旋涡探宝 任务界面
function relicVoApi:showGameDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicGameDialog"
        local td=relicGameDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("relic_game_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestGetData(showDialog, true)
end

-- 旋涡探宝 任务派遣小界面
function relicVoApi:showTaskBeginSD(layerNum,parent,idx,cb)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicGameTaskBeginSD"
        local td = relicGameTaskBeginSD:new()
        local initData = {layerNum = layerNum, parent = parent, width = 540, height = 920, titleStr = getlocal("relic_game_taskDetail"), taskIdx = idx, operateCallBack=cb}
        td:init(initData)
    end
    showDialog()
end

-- 旋涡探宝 月卡直购小界面
function relicVoApi:showMonthCardSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/relic/relicMonthCardSD"
    local td = relicMonthCardSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 640, height = 679, bkg="newUI_bkg6.png", bkgRect=CCRect(13, 13, 2, 2), noTouch=true}
    td:init(initData)
end

-- 秘宝 建筑升级效果预览小界面
function relicVoApi:showBuildUpDisplaySD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/relic/relicBuildUpDisplaySD"
        local td = relicBuildUpDisplaySD:new()

        local curLv = self:getBuildLv()
        local cfg = self:getCfg("bulidList")[curLv]
        local height = 380
        if cfg and cfg.t and cfg.t > 0 then
            height = height + 60
        end

        local initData = {layerNum = layerNum, parent=parent, width = 540, height = height, titleStr = getlocal("relic_month_buildUpDisplay")}
        td:init(initData)
    end
    showDialog()
end

-- 获取展台的坐标集合，有几个坐标，就有几个展台
function relicVoApi:getTowerPosTb()
    local addPosTb = {ccp(317, 489), ccp(525, 532), ccp(115, 549), ccp(424, 661), ccp(214, 701), ccp(320, 854)}
    return addPosTb
end

-- 获取展台装备的秘宝id -1:未解锁  0:未装备 
function relicVoApi:getTowerEquipId(towerId)
    local bRet = 0
    if self:checkTowerUnlock(towerId) == false then
        bRet = -1
        return bRet
    end
    if self.equipList and self.equipList[towerId] then
        bRet = self.equipList[towerId]
    end
    return bRet
end

-- 展台是否解锁
function relicVoApi:checkTowerUnlock(towerId)
    if self.relicList then
        for k, v in pairs(self.relicList) do
            local cfg = self:getRelicCfg(k)
            if cfg and cfg.q == towerId then
                return true
            end
        end
    end
    return false
end

-- 获取当前拥有的秘宝数量
function relicVoApi:getRelicNum()
    local bRet = 0
    if self.relicList then
        bRet = SizeOfTable(self.relicList)
    end
    return bRet
end

-- 获得秘宝的保养等级 (等级)
function relicVoApi:getRelicLevel(relicKey)
    local bRet = 0
    if self.relicList and self.relicList[relicKey] and self.relicList[relicKey][1] then
        bRet = self.relicList[relicKey][1]
    end
    return bRet
end

-- 获得秘宝的修复等级（突破）
function relicVoApi:getRelicGrade(relicKey)
     local bRet = 0
    if self.relicList and self.relicList[relicKey] and self.relicList[relicKey][2] then
        bRet = self.relicList[relicKey][2]
    end
    return bRet
end

function relicVoApi:getRelicCfg(relicKey)
    local cfg = self:getCfg("relicList")
    if relicKey then
        return cfg[relicKey]
    else
        return cfg
    end
end

function relicVoApi:getRelicLevelCfg(relicKey, lv)
    local cfg = self:getCfg("levelList")
    return cfg[relicKey][lv]
end

function relicVoApi:getRelicNameStr(relicKey)
    return getlocal("relic_name_" .. relicKey)
end

function relicVoApi:getRelicPic(relicKey)
    return "relic_pic_"..relicKey..".png"
end

function relicVoApi:getRelicIconPic(relicKey)
    return "relic_icon_"..relicKey..".png"
end

function relicVoApi:getRelicIconBgPic(relicKey)
    local cfg = self:getRelicCfg(relicKey)
    return "relic_propBg_"..cfg.q..".png"
end

function relicVoApi:getRelicKeyOfFragment(fKey)
    local id = tonumber(RemoveFirstChar(fKey))
    return "p" .. id
end

function relicVoApi:getRelicColor(relicKey)
    local tb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange,G_ColorRedFlower,G_PropertyColor24,G_PropertyColor25}
    local cfg = self:getRelicCfg(relicKey)
    return tb[cfg.q]
end

-- 秘宝状态 0=未获得 1=有碎片，不够合成 2=待合成 3=已获得可升级 4=满级
function relicVoApi:getRelicStatus(relicKey)
    local bRet = 0
    if self.relicList then
        -- 已获得
        if self.relicList[relicKey] then
            bRet = 3
            local lv = self:getRelicLevel(relicKey)
            if lv >= self:checkIsMaxLevel(relicKey) then
                bRet = 4
            end
        else
            -- 未获得
            local cfg = self:getRelicCfg(relicKey)
            local curNum = self:getPropNum(cfg.fId)
            local needNum = self:getGradeUpNeedFragmentNum(relicKey, 1)
            if curNum > 0 then
                bRet = 1
                if curNum >= needNum then
                    bRet = 2
                end
            end
        end
    end
    return bRet
end

-- 获取秘宝的拥有效果
function relicVoApi:getRelicOwnAtt(relicKey, lv, noSort)
    local bRet = {}
    local level = lv or self:getRelicLevel(relicKey)
    local cfg = self:getRelicLevelCfg(relicKey, level)
    if cfg and cfg.at and cfg.av then
        for k, v in pairs(cfg.at) do
            if cfg.av[k] then
                bRet[v] = cfg.av[k]
            end
        end
    end
    if noSort ~= true then
        bRet = superEquipVoApi:getEquipAttUpForShow(bRet)
    end
    return bRet
end

-- 获取秘宝的展示效果
function relicVoApi:getRelicShowAtt(relicKey, lv, noSort)
    local bRet = {}
    local level = lv or self:getRelicLevel(relicKey)
    local cfg = self:getRelicLevelCfg(relicKey, level)
    if cfg and cfg.sAt and cfg.sAv then
        for k, v in pairs(cfg.sAt) do
            if cfg.sp[k] and cfg.sAv[k] then
                local tmp = {cfg.sp[k], v, cfg.sAv[k]} -- 类型 属性key 属性值
                table.insert(bRet, tmp)
            end
        end
    end
    if noSort ~= true then
        local attTb = {}
        for k, v in pairs(bRet) do
            local tmp = {}
            tmp[1] = getlocal("ship_name"..v[1]).. G_getLS(""," ") .. getlocal("superEquip_attUp_"..v[2])
            tmp[2] = v[3]
            tmp[3] = v[2]
            table.insert(attTb, tmp)
        end
        bRet = attTb
    end
    return bRet
end

-- 获取几号展台可以展示的秘宝
function relicVoApi:getTowerRelicList(towerId)
    local list = {}
    local cfg = self:getRelicCfg()
    for k, v in pairs(cfg) do
        if v.isShow == 1 and v.q == towerId then
            table.insert(list, k)
        end
    end
    local function sortHandler(a, b)
        if a and b then
            local aid = tonumber(RemoveFirstChar(a)) % 10
            local bid = tonumber(RemoveFirstChar(b)) % 10
            return aid < bid
        end
        return false
    end
    table.sort(list, sortHandler)
    return list
end

function relicVoApi:getPropNum(key)
    local bRet = 0
    local eType = string.sub(key, 1, 1)
    if eType == "f" then
        if self.fragmentList and self.fragmentList[key] then
            bRet = self.fragmentList[key]
        end
    else
        if self.propList and self.propList[key] then
            bRet = self.propList[key]
        end
    end
    return bRet
end

function relicVoApi:getFragmentItem(relicKey)
    local cfg = self:getRelicCfg(relicKey)
    local tmp = {relic={}}
    table.insert(tmp.relic, {[cfg.fId]=cfg.dc, index=1})
    return FormatItem(tmp,nil,true)[1]
end

-- 通过修复等级获取最大保养等级
function relicVoApi:getMaxLevelByGrade(relicKey, grade)
    local tmpGrade = grade or self:getRelicGrade(relicKey)
    if tmpGrade == nil  or tmpGrade == 0 then
        tmpGrade = 1
    end
    local cfg = self:getRelicCfg(relicKey)
    return cfg.stMLv[tmpGrade] or cfg.stMLv[#cfg.stMLv]
end

function relicVoApi:checkIsMaxLevel(relicKey)
    local cfg = self:getRelicCfg(relicKey)
    return cfg.mLv
end

function relicVoApi:getGradeUpNeedFragmentNum(relicKey, grade)
    local cfg = self:getRelicCfg(relicKey)
    return cfg.c[grade]
end

function relicVoApi:checkGradeIsMax(relicKey)
    local grade = self:getRelicGrade(relicKey)
    local cfg = self:getRelicCfg(relicKey)
    return grade >= cfg.mSt
end

function relicVoApi:checkRelicIsDisplay(relicKey)
    local cfg = self:getRelicCfg(relicKey)
    local equipKey = self:getTowerEquipId(cfg.q)
    return G_checkIsSameString(equipKey, relicKey)
end

-- 检查秘宝等级是否达到当前上限
function relicVoApi:checkRelicLevelIsLimit(relicKey)
    local lvMax = self:getMaxLevelByGrade(relicKey)
    return self:getRelicLevel(relicKey) >= lvMax
end

function relicVoApi:getTotalOwnAtt(noSort)
    local bRet = {} 
    if self.relicList then
        for k, v in pairs(self.relicList) do
            local att = self:getRelicOwnAtt(k, nil, true)
            for k1, v1 in pairs(att) do
                if bRet[k1] ~= nil then
                    bRet[k1] = bRet[k1] + v1
                else
                    bRet[k1] = v1
                end
            end
        end
        if noSort ~= true then
            bRet = superEquipVoApi:getEquipAttUpForShow(bRet)
        end
    end
    return bRet
end

function relicVoApi:getTotalShowAtt(noSort)
    local bRet = {} 
    if self.equipList then
        local attMap = {["0"]={}, ["1"]={}, ["2"]={}, ["4"]={}, ["8"]={}} -- key= attKey+attType 比如 dmg0代表全体战舰攻击
        for k, v in pairs(self.equipList) do
            if v ~= 0 then
                local att = self:getRelicShowAtt(v, nil, true)
                for k1, v1 in pairs(att) do
                    if attMap[tostring(v1[1])][v1[2]] == nil then
                        attMap[tostring(v1[1])][v1[2]] = v1[3]
                    else
                        attMap[tostring(v1[1])][v1[2]] = attMap[tostring(v1[1])][v1[2]] + v1[3]
                    end
                end
            end
        end
        if noSort == true then
            return attMap
        end
        -- 按顺序显示
        local mapKey = {"0", "1", "2", "4", "8"}
        for k, v in pairs(mapKey) do
            local tmp = superEquipVoApi:getEquipAttUpForShow(attMap[v])
            for k1, v1 in pairs(tmp) do
                local attStr = getlocal("ship_name"..v) .. getlocal("superEquip_attUp_"..v1[1])
                table.insert(bRet, {attStr, v1[2], v1[1]})
            end
        end
    end
    return bRet 
end

-- 获取一类舰队的加成 1 2 4 8
function relicVoApi:getAttByFleetType(fleetType)
    local ownTb = self:getTotalOwnAtt(true)
    local showTb = self:getTotalShowAtt(true)
    for k, v in pairs(showTb) do
        if G_checkIsSameString(k, 0) or G_checkIsSameString(k, fleetType) then
            for k1, v1 in pairs(v) do
                if ownTb[k1] == nil then
                    ownTb[k1] = v1
                else
                    ownTb[k1] = ownTb[k1] + v1
                end
            end
        end
    end
    return ownTb
end

function relicVoApi:getAttByFleetId(fleetId)
    return self:getAttByFleetType(tankCfg[fleetId].type)
end

function relicVoApi:getRelicBackInfo(relicKey)
    local bRet = {}
    for i = 1, 3, 1 do
        local key = "relic_desc_"..relicKey.."_"..i
        local desc = getlocal(key)
        if desc and string.find(desc, "relic_desc_") == nil then
            table.insert(bRet, desc)
        end
    end
    return bRet
end

function relicVoApi:getFastLevelUpDiff(relicKey)
    local lvDiffNum, needPropNum = 0, 0
    local curLv = self:getRelicLevel(relicKey)
    local curMaxLv = self:getMaxLevelByGrade(relicKey)
    if curMaxLv > curLv then
        for i = curLv, curMaxLv-1, 1 do
            local levelCfg = self:getRelicLevelCfg(relicKey, i)
            if levelCfg.c then
                local item = FormatItem(levelCfg.c, nil, true)[1]
                local curHasNum = self:getPropNum(item.key)
                needPropNum = needPropNum + item.num
                if curHasNum >= needPropNum then
                    lvDiffNum = lvDiffNum + 1
                else
                    needPropNum = needPropNum - item.num
                    do break end
                end
            end
        end
    end
    return lvDiffNum, needPropNum
end

function relicVoApi:getTaskCfg(taskKey)
    return self:getCfg("taskList")[taskKey]
end

-- 0=未开始 1=进行中 2=可领奖
function relicVoApi:getTaskStatus(idx)
    local bRet = 0
    local leftTime = 0
    local taskVo = self:getTaskList(idx)
    if taskVo then
        if taskVo.st and taskVo.st > 0 then
            bRet = 1
            local taskCfg = self:getTaskCfg(taskVo.taskKey)
            if base.serverTime >= (taskVo.st + taskCfg.t) then
                bRet = 2
            else
                leftTime = taskVo.st + taskCfg.t - base.serverTime
            end
        end
    end
    return bRet, leftTime
end

function relicVoApi:initTaskList()
    if self.taskData == nil then
        do return end
    end
    self.taskList = {}
    for k, v in pairs(self.taskData.t) do
        local vo = {}
        vo.idx = k -- 任务idx 用于后端交互
        vo.taskKey = v[1] -- 任务key
        vo.heroLimit = v[2] -- 指定将领key
        vo.st = v[3] or 0 -- 开始时间
        vo.heroList = v[4] -- 派遣的将领
        table.insert(self.taskList, vo)
    end
    local function sortHandler(a, b)
        if a and b then
            local aStatus = self:getTaskStatus(a.idx)
            local bStatus = self:getTaskStatus(b.idx)
            if aStatus == bStatus then
                if aStatus == 2 or aStatus == 0 then
                    local aCfg = self:getTaskCfg(a.taskKey)
                    local bCfg = self:getTaskCfg(b.taskKey)
                    if aCfg.q == bCfg.q then
                        return a.idx < b.idx
                    else
                        return aCfg.q > bCfg.q
                    end
                else
                    return a.st < b.st
                end
            else
                return aStatus > bStatus
            end
        end
        return false
    end
    table.sort(self.taskList, sortHandler)
end

function relicVoApi:getTaskList(idx)
    if self.taskList == nil then
        do return end
    end
    if idx then
        for k, v in pairs(self.taskList) do
            if v.idx == idx then
                return v
            end
        end
    else
        return self.taskList
    end
end

-- 获取今天完成任务的次数以及刷新时间戳
function relicVoApi:getTodayTaskBeginNum()
    local num, time = 0, 0
    if self.taskData then
        num = self.taskData.c or 0
        time = self.taskData.s or 0
        -- 跨天重置
        if G_isToday(time) == false then
            num = 0
        end
    end
    return num, time
end

-- 获取购买的任务次数以及购买的次数使用次数(跨天不重置)
function relicVoApi:getBuyTaskNumAndUse()
    local num, use = 0, 0
    if self.taskData then
        num = self.taskData.bc or 0
        use = self.taskData.ubc or 0
        if self.taskData.s and G_isToday(self.taskData.s) == false then
            if use > 0 then
                num = num - use
            end
            use = 0
        end
    end
    return num, use
end

-- 获取今天购买任务次数的次数以及刷新时间戳
function relicVoApi:getTodayBuyTaskNum()
    local num, time = 0, 0
    if self.taskData then
        num = self.taskData.bsc or 0
        time = self.taskData.bs or 0
        -- 跨天重置
        if G_isToday(time) == false then
            num = 0
        end
    end
    return num, time
end

-- 月卡增加基础任务次数
function relicVoApi:getMonthAddTaskNum()
    local num = 0
    if self:checkMonthActive() == true then
        num = self:getCfg("bLimit")
    end
    return num
end

-- 建筑增加基础任务次数
function relicVoApi:getBuildAddTaskNum()
    local num = 0
    local buildLv = self:getBuildLv()
    local cfg = self:getCfg("bulidList")
    if cfg and cfg[buildLv] then
        num = cfg[buildLv].t
    end
    return num
end

-- 获取当前剩余的任务次数和上限
function relicVoApi:getTaskTimes()
    local baseNum = self:getCfg("taskLimit") + self:getMonthAddTaskNum() + self:getBuildAddTaskNum()
    local buyNum = self:getBuyTaskNumAndUse() -- 购买的次数不影响上限
    local beginNum = self:getTodayTaskBeginNum()
    local max = baseNum + buyNum
    local cur = max - beginNum
    if cur < 0 then
        cur = 0
    end
    return cur, baseNum
end

-- 进度奖励宝箱 当前可领个数
function relicVoApi:getRewardBoxNum()
    local cur, need = self:getRewardBoxSchedule()
    local num = math.floor(cur / need)
    return num
end

-- 进度奖励宝箱 当前进度
function relicVoApi:getRewardBoxSchedule(flag)
    local cur, need = 0, self:getCfg("taskBox")
    if self.taskData then
        cur = self.taskData.tal or 0
    end
    if flag == true then
        cur = cur % need
    end
    return cur, need
end

-- 是否激活月卡
function relicVoApi:checkMonthActive()
    local flag = false
    local leftTime = 0
    if self.monthCardData and self.monthCardData[1] then
        local endTime = self.monthCardData[1]
        if base.serverTime < endTime then
            flag = true
            leftTime = endTime - base.serverTime
        end
    end
    return flag, leftTime
end

-- 今日是否已领取过月卡奖励
function relicVoApi:checkMonthDailyRwdGet()
    if self.monthCardData and self.monthCardData[2] then
        local time = G_getWeeTs(self.monthCardData[2])
        if time >= G_getWeeTs(base.serverTime) then
            return true
        end
    end
    return false
end

function relicVoApi:checkCanBuyTaskNum()
    local num = self:getTodayBuyTaskNum()
    local limitNum = self:getCfg("gtLimit")
    if num >= limitNum then
        return false, 0
    end
    return true, limitNum - num
end

-- 检查将领是否已经其他任务中，派遣了
function relicVoApi:checkHeroIsBegin(hid)
    local taskList = self:getTaskList()
    if taskList then
        for k, v in pairs(taskList) do
            if v.heroList then
                for k2, v2 in pairs(v.heroList) do
                    if G_checkIsSameString(v2, hid) == true then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- 获取可以派遣的将领列表（出征的也可以使用，但是其他任务派遣的将领不可用）
function relicVoApi:getCanUseHeroList(needStar, needLv)
    local bRet = {}
    local list= heroVoApi:getHeroList()
    for k, v in pairs(list) do
        if self:checkHeroIsBegin(v.hid) == false and v.productOrder >= needStar and v.level >= needLv then
            table.insert(bRet, v)
        end
    end
    local function sortHandler(a, b)
        if a and b then
            if a.level == b.level then
                local aid = tonumber(RemoveFirstChar(a.hid))
                local bid = tonumber(RemoveFirstChar(b.hid))
                return aid < bid
            else
                return a.level < b.level
            end
        end
        return false
    end
    table.sort(bRet, sortHandler)
    return bRet
end

-- 检查任务是否有指定将领 有：返回将领key 无：返回nil
function relicVoApi:getTaskLimitHero(taskIdx)
    local taskVo = self:getTaskList(taskIdx)
    if taskVo and taskVo.heroLimit and taskVo.heroLimit ~= 0 then
        return taskVo.heroLimit
    end
    return nil
end

-- 获取任务所需的将领数量
function relicVoApi:getTaskNeedHeroNum(taskIdx)
    local taskVo = self:getTaskList(taskIdx)
    local taskCfg = self:getTaskCfg(taskVo.taskKey)
    -- 有指定将领+1
    if self:getTaskLimitHero(taskIdx) ~= nil then
        return taskCfg.rn + 1
    end
    return taskCfg.rn
end

-- 任务 自动选择将领
-- canNotUseHero:不可用的将领
function relicVoApi:taskAutoSelectHero(taskIdx, canNotUseHero)
    local bRet = {}
    local taskVo = self:getTaskList(taskIdx)
    local taskCfg = self:getTaskCfg(taskVo.taskKey)
    local canUse = self:getCanUseHeroList(taskCfg.s, taskCfg.lv)
    local needHeroNum = self:getTaskNeedHeroNum(taskIdx)
    local limitHeroKey = self:getTaskLimitHero(taskIdx)
    if canNotUseHero == nil then
        canNotUseHero = {}
    end
    if limitHeroKey ~= nil and limitHeroKey ~= 0 then -- 先找指定的将领
        needHeroNum = needHeroNum - 1
        for k, v in pairs(canUse) do
            if canNotUseHero and canNotUseHero[v.hid] == true then
            else
                if G_checkIsSameString(v.hid, limitHeroKey) == true then
                    table.insert(bRet, v)
                    canNotUseHero[v.hid] = true
                end
            end
        end
    end
    for k, v in pairs(canUse) do
        if canNotUseHero and canNotUseHero[v.hid] == true then
        else
            table.insert(bRet, v)
            needHeroNum = needHeroNum - 1
            if needHeroNum <= 0 then
                do break end
            end
        end
    end
    return bRet
end

-- 检查是否有可以派遣的任务
function relicVoApi:checkHasCanBeginTask()
    local taskList = self:getTaskList()
    for k, v in pairs(taskList) do
        if self:getTaskStatus(v.idx) == 0 then
            return true
        end
    end
    return false
end

-- 任务一键派遣
function relicVoApi:taskBeginOneKey(cb)
    local beginNum = self:getTaskTimes()
    if beginNum > 0 then
        local ids, hids = {}, {}
        local useHeroKeyMap = {}
        local taskList = self:getTaskList()
        for k, v in pairs(taskList) do
            -- print("k === ", v, v.idx)
            if self:getTaskStatus(v.idx) == 0 then
                local canUse = self:taskAutoSelectHero(v.idx, useHeroKeyMap)
                local needHeroNum = self:getTaskNeedHeroNum(v.idx)
                if #canUse == needHeroNum then
                    local tmpHids = {}
                    for k2, v2 in pairs(canUse) do
                        useHeroKeyMap[v2.hid] = true
                        table.insert(tmpHids, v2.hid)
                    end
                    table.insert(ids, v.idx)
                    table.insert(hids, tmpHids)
                    if #ids >= beginNum then
                        do break end
                    end
                end
            end
        end
        -- print("ids, hids ===== ")
        -- G_dayin(ids)
        -- G_dayin(hids)
        if #ids > 0 and #ids == #hids then
            self:requestTaskOneKey(cb, ids, hids)
        else
            G_showTipsDialog(getlocal("relic_game_taskPrompt9"))
        end
    end
end

function relicVoApi:getBuildLv()
    local vo = buildingVoApi:getBuildiingVoByBId(127)
    if vo and vo.level then
        return vo.level
    end
    return 1
end

function relicVoApi:checkBuildMaxLv()
    local maxLv = buildingVoApi:canUpgradeMaxLevel(21)
    if self:getBuildLv() >= maxLv then
        return true
    end
    return false
end