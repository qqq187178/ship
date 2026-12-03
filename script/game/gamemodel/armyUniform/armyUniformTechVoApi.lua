require "luascript/script/config/gameconfig/uniformTechCfg"
-- 军装扩展（军装制作技术）
armyUniformTechVoApi = {
    itemTb = {}, -- 系统材料信息
    queue = {}, -- 升级队列 {t1101, st, et}
    maxPointKey = nil, -- 当前解锁的最大的技术点id
    isFinished = nil, -- 当前节点研究完成的状态
    nowPoint = nil, -- 当前所处的节点
    propDailyResource = {}, -- 道具产出数量
    resDailyFlag=1,
    qFlag = nil, -- 军装品质是否达到开启条件
}

-- 清理数据
function armyUniformTechVoApi:clear()
    self.itemTb = {}
    self.queue = {}
    self.maxPointKey = nil
    self.isFinished = nil
    self.nowPoint = nil
    self.propDailyResource = {}
    self.resDailyFlag = 1
    self.qFlag = nil
end

function armyUniformTechVoApi:initData(data)
    if data.props then
        self.itemTb = data.props
    end

    if data.point then
        self.nowPoint = data.point

        local key = data.point.pid
        local isFinished = data.point.s
        if data.point.pid then
            self.maxPointKey = key
        end
        -- self.maxPointKey = "t1101"

        self.isFinished = isFinished

        if isFinished == 0 then -- 研究中呢
            self.queue = {key, data.point.st, data.point.et}
        end
    end

    if data.info and data.info.resList then
        self:setPropDailyRes(data.info.resList)
    end

    if data.c then
        self.qFlag = data.c
    end
end

-- 当前所处的节点信息
function armyUniformTechVoApi:getNowPoint()
    return self.nowPoint
end

-- 系统道具的数量
function armyUniformTechVoApi:getItemNum(key)
	local itemNum = 0
	if key and self.itemTb[key] then
		itemNum = self.itemTb[key] or 0
	end
	return itemNum
end

-- 更新道具数量
function armyUniformTechVoApi:addItemNum(key, num)
	local oldNum = self:getItemNum(key)
	self.itemTb[key] = oldNum + num
end

-- 开关开了没
function armyUniformTechVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("AUProduct")
end

-- 判断是否已经解锁
function armyUniformTechVoApi:checkOpen(showTips)
    if self:checkSwitchOpen() == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel() < self:getConfig()["levelLimit"] then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {self:getConfig()["levelLimit"]}), 28)
        end
        return false
    end
    if self:isUnlock() == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("auProduct_tipsUnlock", {getlocal("alienArms_shipColor"..self:getConfig("qualityNeed"))}), 28)
        end
        return false
    end
    return true
end

-- 读取配置
function armyUniformTechVoApi:getConfig(key)
    if key then
        return uniformTechCfg[key]
    else
        return uniformTechCfg
    end
end

-- 是不是达到了进入系统的开启条件（当前方案装配的军装全部达到了指定品质--紫色）
function armyUniformTechVoApi:isUnlock()
    local isUnlock = false
    if self.qFlag == true then -- 刚进游戏不会返军装模块的数据，后端直接给哥哥标识
        isUnlock = true
    end
    local pid = armyUniformVoApi:getPlanId()
    local pList = armyUniformVoApi:getPlanList()
    local qualityMax = armyUniformVoApi:getQuiMax()

    if pid > 0 and pList and pList[pid] and SizeOfTable(pList[pid]) >= armyUniformVoApi:getConfig("equipNums") then
        local reachFlag = true
        local needQuality = self:getConfig("qualityNeed") -- 紫色
        for k, v in pairs(pList[pid]) do
            local auVo = armyUniformVoApi:getUniformVo(v)
            if v==0 or auVo == nil then
                reachFlag = false
                do break end
            else
                local ucfg = armyUniformVoApi:getUniformCfg(auVo.key)
                if ucfg.quality < needQuality then
                    reachFlag = false
                    do break end
                end 
            end
        end
        isUnlock = reachFlag
    end
    return isUnlock
end

-- 当前正在研究的节点数据
function armyUniformTechVoApi:getStudyInfo()
    -- return {"t1101", 2035288800, 2035375200}
    return self.queue
end

-- 判断是不是有正在研究的科技
function armyUniformTechVoApi:getStudyLeftTime()
    local nowP = self:getNowPoint() 
    local leftTime
    if nowP and nowP.s == 0 and base.serverTime >= nowP.st and base.serverTime < nowP.et then
        leftTime = nowP.et - base.serverTime
    end
    return leftTime, nowP
end

-- 获取某个位置最大的节点id和第一个节点id
function armyUniformTechVoApi:getSpecialNodeID(pos)
    local maxLv = armyUniformTechVoApi:getMaxPNum()
    local nodeNum = self:getTechNumCfg()

    local curPosFirstIndex = pos*1000+1*100+1
    local curPosMaxIndex = pos*1000+nodeNum*100+maxLv

    return curPosFirstIndex, curPosMaxIndex
end

function armyUniformTechVoApi:getStudyingData()
    local retData
    local queueInfo = self:getStudyInfo()
    if queueInfo and next(queueInfo) then
        local pid = queueInfo[1]
        local showPos = tonumber(string.sub(pid, 2, 2))
        local st = queueInfo[2]
        local et = queueInfo[3]

        retData={posIdx=showPos, pid=pid, st=st, et=et}
    end
    return retData
end

-- 当前可以研究的是哪个节点
function armyUniformTechVoApi:getCurNodeInfo()
    local ret
    if self.maxPointKey then
        local index = tonumber(string.sub(self.maxPointKey, 2))
        -- 位置
        local posIndex = math.floor(index/1000)
        -- 节点
        local nodeIdx = math.floor(index/100) - posIndex*10
        -- 等级
        local lv = index - posIndex*1000 - nodeIdx*100
        ret = {pos=posIndex, nodeIdx=nodeIdx, lv=lv}
    end
    return ret
end

-- 当前可以研究的第一个节点
function armyUniformTechVoApi:getCurNodeIdx()
    local key = "t1101"
    local reachMax = false
    if self.maxPointKey then
        if self.isFinished == 0 then
            key = self.maxPointKey
        else
            local curPointCfg = self:getPointCfg(self.maxPointKey)
            if curPointCfg.next then
                key = curPointCfg.next
            else
                reachMax = true
                key = self.maxPointKey
            end
        end
    end
    return key, reachMax
end

-- 判断某一个节点是不是可以研究 0 可以研究 -1 研究中 -2 研究完成了 -3 前置条件没完成
function armyUniformTechVoApi:getStudyFlag(pointId)
    local nowP = self:getNowPoint() -- {pid="t1101", s=0, st=****, et=*****}
    local firstNode = "t"..(1*1000+1*100+1) -- 第一个节点
    local flag = -3
    if nowP == nil or nowP.pid == nil then -- 第一个节点
        if pointId == firstNode then
            flag = 0
        else
            flag = -3
        end
    else
        local curStudyKey = nowP.pid
        local nodeIndex = tonumber(string.sub(curStudyKey, 2))
        local checkNodeIndex = tonumber(string.sub(pointId, 2))
        if checkNodeIndex <= nodeIndex then -- 研究完成的
            flag = -2
        elseif checkNodeIndex > nodeIndex then -- 没解锁的
            flag = -3
        end

        if nowP.s == 0 then -- 有正在研究的
            if pointId == nowP.pid then
                if base.serverTime >= nowP.st and base.serverTime < nowP.et then -- 研究中的
                    flag = -1
                elseif base.serverTime >= nowP.et then -- 研究完成了
                    flag = -2
                end
            end
        else -- 没有正在研究的节点
            local pCfg = self:getPointCfg(curStudyKey) -- 已经研究完成的最后一个节点
            if pCfg.next and pointId == pCfg.next then -- 可以研究的
                flag = 0
            end
        end
    end
    return flag
end

-- 某个位置某个节点加成的是那种属性
function armyUniformTechVoApi:getEffAttType(posIdx, nodeIdx)
    local firstPointIndex = (posIdx*1000+nodeIdx*100+1)
    local key = "t"..firstPointIndex
    local pCfg = self:getPointCfg(key)
    return pCfg.attrType
end

-- 获取某个节点当前的等级
function armyUniformTechVoApi:getNodeLv(posIdx, nodeIdx)
    local curLv = 0
    local maxLv = self:getMaxPNum()
    local maxUnlockNode = self:getActiveMaxNode()
    if maxUnlockNode then
        local index = tonumber(string.sub(maxUnlockNode, 2))
        local curPos = math.floor(index/1000)
        local curIdx = math.floor(index/100) - curPos*10
        local lv = index - curPos*1000 - curIdx*100

        if posIdx == curPos then
            if (nodeIdx and nodeIdx <= curIdx) then
                if nodeIdx == curIdx then
                    curLv = lv
                else
                    curLv = maxLv
                end
            end
        elseif posIdx < curPos then
            curLv = maxLv
        end
    end

    return curLv
end

-- 某位置的图标、名字
function armyUniformTechVoApi:getTypePicAndName(pos)
    return "aumTech_posIcon_"..pos..".png", getlocal("auProduct_lb_pos"..pos.."Name")
end

-- 某个节点的名字
function armyUniformTechVoApi:getNodeName(type, nodeIdx)
    local icon, posName = self:getTypePicAndName(type)
    return getlocal("auProduct_nodeName_"..nodeIdx, {posName})
end

-- 获取某个技术节点的配置
function armyUniformTechVoApi:getPointCfg(pid)
    return self:getConfig("pointList")[pid]
end

-- 每个武器技术方向数
function armyUniformTechVoApi:getTechNumCfg()
    return self:getConfig("techNum")
end

-- 每个技术方向最大等级
function armyUniformTechVoApi:getMaxPNum()
    return self:getConfig("maxPoint")
end

-- 某个位置的最大节点数量
function armyUniformTechVoApi:getMaxPointNum(posIdx)
    return self:getTechNumCfg()*self:getMaxPNum()
end

-- 当前已经解锁的最大的技术节点
function armyUniformTechVoApi:getUnlockMaxKey()
    return self.maxPointKey
end

-- 判断某个技术节点解锁了没
function armyUniformTechVoApi:checkPointUnlcok(pid)
    local unlock = false
    local checkPid = tonumber(string.sub(pid, 2))
    local maxUnlockPid = self:getActiveMaxNode()
    if maxUnlockPid and checkPid <= tonumber(string.sub(maxUnlockPid, 2)) then
        unlock = true
    end
    return unlock
end

-- 某个位置当前已经升级解锁的节点数量
function armyUniformTechVoApi:getUnlockNumByPos(posIdx)
    local pointCountTotal = self:getMaxPointNum(posIdx)
    local unlockNum = 0
    local idTb = self:getIdTbByPos(posIdx)
    for k, v in pairs(idTb) do
        for kk, vv in pairs(v) do
            if self:checkPointUnlcok(vv) == true then
                unlockNum = unlockNum + 1
            end
        end
    end
    return unlockNum, pointCountTotal
end

-- 一共解锁了多少个技术节点
function armyUniformTechVoApi:getUnlockTotalNum()
    local allNodeNum = 0
    local total = 0
    local typeNum = self:getConfig("typeNum")
    for i = 1, typeNum, 1 do
        local unlockNum, nodeCount = self:getUnlockNumByPos(i)
        total = total + unlockNum
        allNodeNum = allNodeNum + nodeCount
    end
    return total, allNodeNum
end

-- 排序后的buffid
function armyUniformTechVoApi:getSkillIdTb()
    local buffList = self:getConfig("skillList")

    local idTb = {}
    local skillData = {}
    for k, v in pairs(buffList) do
        table.insert(skillData, v)
    end

    local function sortFunc(a,b)
        if a and b and a.pointNeed and b.pointNeed then
            return tonumber(a.pointNeed)<tonumber(b.pointNeed)
        end
    end
    table.sort(skillData, sortFunc)

    for k, v in pairs(skillData) do
        table.insert(idTb, v.buffID)
    end

    return idTb, #idTb
end

-- 判断某个技能激活了没
function armyUniformTechVoApi:checkBuffActive(bid)
    local activeFlag = false
    local bData = self:getSkillData(bid)
    if bData and bData.unlock == true then
        activeFlag = true
    end
    return activeFlag, bData
end

-- 技能信息
function armyUniformTechVoApi:getSkillData(sid)
    local skillCfg = self:getConfig("skillList")
    local skillTb = {}
    local unlockPNumTotal = self:getUnlockTotalNum()
    local idTb, sNum = self:getSkillIdTb()
    for k, v in pairs(idTb) do
        local eachCfg = skillCfg[v]
        local descParamTb = {}
        if v == "b3" then
            table.insert(descParamTb, eachCfg.value1)
        elseif v == "b4" then
            table.insert(descParamTb, eachCfg.value1*100)
        end
        local nameStr = getlocal("auProduct_skillName_"..v) -- 技能名字
        local descStr = getlocal("auProduct_skillDesc_"..v, descParamTb) -- 技能描述
        local iconStr = "aumTech_skillIcon_"..v..".png" -- 技能图标
        local unlockFlag = false -- 解锁状态
        local needPoint = eachCfg.pointNeed 
        if needPoint and unlockPNumTotal >= needPoint and self:checkOpen(false)==true then
            unlockFlag = true
        end
        skillTb[v] = {unlock=unlockFlag, icon=iconStr, name=nameStr, desc=descStr, id=v, cfg=eachCfg, skillValue=eachCfg.value1}
    end
    if sid and skillTb[sid] then
        do return skillTb[sid] end
    end
    return skillTb
end

-- 某个位置的节点id集合
function armyUniformTechVoApi:getIdTbByPos(posIdx, subPosIdx)
    local idTb = {}
    local pNum = self:getTechNumCfg() -- 节点数
    local maxLv = self:getMaxPNum() -- 每个节点的最大
    for i = 1, pNum, 1 do
        local subIdTb = {}
        for ii = 1, maxLv, 1 do
            local idNum = posIdx*1000+i*100+ii
            local pKey = "t"..idNum
            if self:getPointCfg(pKey) then
                table.insert(subIdTb, pKey)
            end
        end
        table.insert(idTb, subIdTb)
    end
    if subPosIdx then
        return idTb[subPosIdx]
    else
        return idTb
    end
end

-- 当前生效的属性信息
function armyUniformTechVoApi:getCurAttInfo()
    local attInfo = {}
    local maxKey = self:getActiveMaxNode()
    if maxKey then
        local pointCfg = self:getPointCfg(maxKey)
        if pointCfg and pointCfg.attr then
			attInfo = pointCfg.attr
		end
    end
	return attInfo
end

-- 格式化某种属性的显示格式
function armyUniformTechVoApi:formatAttInfo(attType, attValue)
    local attNameStr = getlocal("property_"..attType)
    local attValueStr 
    if attType == "arp" or attType == "armor" or attType == "troopsAdd" or attType == "first" then
        attValueStr = getlocal("sample_build_des_07_d98", {attValue})
    else
        attValueStr = getlocal("armorMatrix_suit_add_attr", {attValue*100})
    end
    return attNameStr, attValueStr
end

-- 格式化属性信息 
-- showAttData {key=value, key1=value1, ……} 
-- formatInfo {{nStr=****, vStr=*****, index=1}, {nStr=****, vStr=*****, index=2}, ……}
function armyUniformTechVoApi:formatCurAtt(showAttData, needSort)
    local attData = self:getCurAttInfo()
    if showAttData then
        attData = showAttData
    end
    local formatInfo = {}
    local attrIndex={dmg=1,maxhp=2,accuracy=3,evade=4,crit=5,anticrit=6,arp=7,armor=8,critDmg=9,decritDmg=10}

	if attData then
		for k, v in pairs(attData) do
            local sortIndex = 100
            if attrIndex[k] then
                sortIndex = v
            end
			local attNameStr, attValueStr = self:formatAttInfo(k, v)
			table.insert(formatInfo, {nStr=attNameStr, vStr=attValueStr, index=sortIndex})
		end
        if needSort == true then
            local function sortFunc(a,b)
                if a and b and a.index and b.index then
                    return tonumber(a.index)<tonumber(b.index)
                end
            end
            table.sort(formatInfo, sortFunc)
        end
	end
    return formatInfo
end

-- 当前生效属性对应的最后一个已经解锁完成的节点
function armyUniformTechVoApi:getActiveMaxNode()
    local retNode
    local nPoint = self:getNowPoint()
    if nPoint and nPoint.pid then
        local pKey = nPoint.pid
        local state = nPoint.s
        if state == 0 and base.serverTime >= nPoint.st and base.serverTime < nPoint.et then -- 有研究中的
            local nodeCfg = self:getPointCfg(pKey)
            retNode = nodeCfg.pre
        else -- 研究完成的
            retNode = nPoint.pid
        end
    end
    return retNode
end

-- 大地图道具产出相关
function armyUniformTechVoApi:getPropGatherUpByType(resType)
	local max=0
	if resType then
        local rList = self:getConfig("resList")
        for k, v in pairs(rList) do
            if resType == v.res then
                max = v.maxNum
                do break end
            end
        end
	end
    return max
end

function armyUniformTechVoApi:checkUpdateDailyRes()
	if self.propDailyResource and self.propDailyResource.ts then
		if G_isToday(self.propDailyResource.ts)==false then
			self.propDailyResource={}
			self.propDailyResource.ts=G_getWeeTs(base.serverTime)+86400
			self:setResDailyFlag(0)
		end
	end
end

function armyUniformTechVoApi:setPropDailyRes(resData)
	if resData then
		self.propDailyResource=resData
		self:checkUpdateDailyRes() 
		self:setResDailyFlag(0)
	end
end

function armyUniformTechVoApi:getPropDailyResByType(resType)
	local num=0
	if resType and self.propDailyResource and self.propDailyResource[resType] then
		num=tonumber(self.propDailyResource[resType]) or 0
	end
	return num
end

function armyUniformTechVoApi:setPropDailyResByType(resType,num)
	if self.propDailyResource==nil then
		self.propDailyResource={}
	end
	if resType then
		self.propDailyResource[resType]=num
		self:setResDailyFlag(0)
	end
end

function armyUniformTechVoApi:getResDailyFlag()
	return self.resDailyFlag
end
function armyUniformTechVoApi:setResDailyFlag(resDailyFlag)
	self.resDailyFlag=resDailyFlag
end

-- 模块初始化
function armyUniformTechVoApi:requestInit(callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:auProduct_init(requestCallBack)
end

-- 升级
function armyUniformTechVoApi:upgrade(callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:auProduct_up(requestCallBack)
end

-- 立即研究
function armyUniformTechVoApi:upgradeImme(callBack, gemCost)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            -- 刷新钻石
            playerVoApi:setGems(playerVoApi:getGems()-gemCost)

            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:auProduct_up2(requestCallBack)
end

-- 加速
function armyUniformTechVoApi:speedup(speedType, callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack(sData)
            end
        end
    end
    socketHelper:auProduct_speedup(speedType, requestCallBack)
end

-- 取消升级
function armyUniformTechVoApi:cancel(callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:auProduct_cancel(requestCallBack)
end

-- 主界面
function armyUniformTechVoApi:showMainDialog(layerNum, callFunc)
    local function refreshFunc()
		require("luascript/script/game/scene/gamedialog/armyUniform/armyUniformTechDialog")
        local titleKey="auProduct_lb_dialogTitle"
		local openDialog=armyUniformTechDialog:new(callFunc)
		local tabTb ={}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(titleKey), true, layerNum);
		sceneGame:addChild(vd,layerNum+1)
	end
	self:requestInit(refreshFunc)
end

-- 技能信息弹板
function armyUniformTechVoApi:showSkillSD(layerNum, sid)
    require("luascript/script/game/scene/gamedialog/armyUniform/armyUniformTechSkillSD")
    local sInfo = armyUniformTechVoApi:getSkillData(sid)
	local td = armyUniformTechSkillSD:new(sid, sInfo)
	local params = {layerNum = layerNum, titleStr = sInfo.name, width = 540, height = 305, dataTb={}}
	td:init(params)
end

-- 升级面板
function armyUniformTechVoApi:showStudyDialog(layerNum, callFunc, tag)
    require("luascript/script/game/scene/gamedialog/armyUniform/armyUniformTechStudyDialog")
    local titleKey="auProduct_lb_dialogTitle"
    local openDialog=armyUniformTechStudyDialog:new(callFunc, tag)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(titleKey), true, layerNum);
    sceneGame:addChild(vd,layerNum+1)
end

-- 道具获取途径的弹板
function armyUniformTechVoApi:showPropGetSD(layerNum, propInfo)
    require("luascript/script/game/scene/gamedialog/armyUniform/armyUniformTechPropGetSD")
	local td = armyUniformTechPropGetSD:new(propInfo)
    local getWayArr = self:getConfig("from")
	local params = {layerNum = layerNum, titleStr = getlocal("tactical_getWay"), width = 540, height = 400, dataTb={getWayArr=getWayArr}}
	td:init(params)
end

-- 节点的等级信息弹板
function armyUniformTechVoApi:showNodeLvSD(posIdx, nodeIdx, layerNum)
    require("luascript/script/game/scene/gamedialog/armyUniform/armyUniformTechNodeLvSD")
	local td = armyUniformTechNodeLvSD:new(posIdx, nodeIdx)
    local titleStr = self:getNodeName(posIdx, nodeIdx)
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 475, dataTb={}}
	td:init(params)
end
