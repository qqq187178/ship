require("luascript/script/game/gamemodel/dormitory/dormitoryVo")
require("luascript/script/config/gameconfig/dormitoryCfg")

dormitoryVoApi = {
    fbag = nil, -- 碎片背包
    furnbag = nil, -- 家具背包
    pbag = nil, -- 材料背包
    roomstate = nil, -- 房间状态
    dispatchstate = nil, -- 派遣状态

    managerLv = nil, -- 管理室等级

    rewardLv = nil, -- 管理室升级奖励领取进度

    history = nil,
    acceTimes = nil,
    sweepTimes = nil,

    mainDialog = nil, -- 主界面
    mainMgdLb = nil,
    isVisiting = false,

    troops = nil,
    enoughs = nil,
    chooseTime = nil,
    damage=nil,
    sendTimes=nil,

    allAttr = {},
    allSpAttr = {},

    init = nil,
    
    dispatchBoxIdx = nil, -- 当前可领取宝箱的序号，用来找配置
    initTime = nil, -- 初始化数据时间戳
}

--——————————————————————数据管理————————————————————————————
function dormitoryVoApi:clear()
	if self.fbag then
		for k,v in pairs(self.fbag) do
			self.fbag[k]=nil
		end
	end
	self.fbag=nil

    if self.furnbag then
        for k,v in pairs(self.furnbag) do
            self.furnbag[k] = nil
        end
    end
    self.furnbag = nil

    if self.pbag then
        for k,v in pairs(self.pbag) do
            self.pbag[k] = nil
        end
    end
    self.pbag = nil

    if self.roomstate then
        for k,v in pairs(self.roomstate) do
            self.roomstate[k] = nil
        end
    end
    self.roomstate = nil

    if self.dispatchstate then
        for k,v in pairs(self.dispatchstate) do
            self.dispatchstate[k] = nil
        end
    end
    self.dispatchstate = nil

    if self.troops then
        for k,v in pairs(self.troops) do
            self.troops[k] = nil
        end
    end
    self.troops = nil
    if self.enoughs then
        for k,v in pairs(self.enoughs) do
            self.enoughs[k] = nil
        end
    end
    self.enoughs = nil
    self.chooseTime = nil

    self.roomstate = nil

    self.managerLv = nil

    self.history = nil

    self.rewardLv = nil
    self.mainDialog = nil
    self.isVisiting = false
    self.timeLbList = nil
    self.acceTimes = nil
    self.sweepTimes = nil
    self.damage=nil
    self.sendTimes = nil
    self.init = nil
    self.allAttr= {}
    self.allSpAttr = {}

    self.dispatchBoxIdx = nil
    self.initTime = nil
end

function dormitoryVoApi:onRefreshData(data)
    if self.init == nil then
        self.fbag = {}
        self.furnbag = {}
        self.pbag = {}
        self.roomstate = {}
        self.dispatchstate = {}
        self.troops = {}
        self.enoughs = {}
        self.chooseTime = 0
        self.managerLv = 0
        self.acceTimes = 0
        self.sendTimes = 0
        self.rewardLv = {}
        self.init = true
    end
    if data ~= nil then
        
        self.initTime = base.serverTime

        if data.furniture ~= nil then
            self.furnbag = {}
            for k,v in pairs(data.furniture) do
                local vo = dormitoryVo:new()
                vo:initWithData(k,v)
                table.insert(self.furnbag,vo)
            end
            local comp = function(a,b)
                local acfg = self:getFurnCfgById(a.FID)
                local bcfg = self:getFurnCfgById(b.FID)
                if a.isUsed ~= b.isUsed then
                    return a.isUsed
                elseif a.lv ~= b.lv then
                    return a.lv > b.lv
                elseif acfg.quality ~= bcfg.quality then
                    return acfg.quality > bcfg.quality
                elseif acfg.furnitureType ~= bcfg.furnitureType then
                    return acfg.furnitureType < bcfg.furnitureType
                else
                    return a.FID > b.FID
                end
            end
            table.sort(self.furnbag,comp)
        end
        -- G_dayin(self.furnbag)
        if data.props ~= nil then
            self.fbag = {}
            self.pbag = {}
            for k,v in pairs(data.props) do
                if string.sub(k,1,1) == "f" then
                    self.fbag[k] = v
                elseif string.sub(k,1,1) == "p" or string.sub(k,1,1) == "b" then
                    self.pbag[k] = {key=k,value=v}
                end
            end
            local comp = function(a,b)
                return tonumber(RemoveFirstChar(a.key)) < tonumber(RemoveFirstChar(b.key))
            end
            table.sort(self.pbag,comp)
        end
        if data.gid then
            self.dispatchBoxIdx = tonumber(data.gid) or 0
        end
        if data.room ~= nil then
            -- self.roomstate = {}
            for k,v in pairs(data.room) do
                self.roomstate[k] = v
            end
        end
        if data.queue ~= nil then
            -- self.dispatchstate = {}
            for k,v in pairs(data.queue) do
                self.dispatchstate[k] = v
            end
        end
        if data.level ~= nil then
            self.managerLv = data.level
        end
        if data.info.levelupReward ~= nil then
            self.rewardLv = data.info.levelupReward
        end
        if data.info.historyFurnitures then
            self.history = data.info.historyFurnitures
        end
        if data.info.speedupTimes then
            self.acceTimes = data.info.speedupTimes
        end
        if data.info.cleanupTimes then
            self.sweepTimes = data.info.cleanupTimes
        end
        if data.info.troops then
            self.troops = data.info.troops
        end
        if data.info.enough then
            self.enoughs = data.info.enough
        end
        if data.info.chooseTime then
            self.chooseTime = data.info.chooseTime
        end
        if data.info.damage then
            self.damage = data.info.damage
        end
        if data.info.sendTimes then
            self.sendTimes = data.info.sendTimes
        end
        if data.attr and data.attr.attr then
            self.allAttr = data.attr.attr
        end
        if data.attr and data.attr.specialAttr then
            self.allSpAttr = data.attr.specialAttr
        end
        -- socketHelper:dormitory_getAllAttr(function (fn,data)
        --     local ret, sData = base:checkServerData(data)
        --     if ret == true then
        --         self.allAttr = sData.data.attr
        --         self.allSpAttr = sData.data.specialAttr
        --     end
        -- end)
    else
    self.isVisiting = false
        -- self:initFalseData()
    end

    return true
end

function dormitoryVoApi:initAttr(data)
    if data ~= nil then
        self.allAttr = data.attr
        self.allSpAttr = data.specialAttr
    end
end

function dormitoryVoApi:isOpen()
    local isOpen=G_checkSwitchOpen("dormitory")
    return isOpen
end

function dormitoryVoApi:getOpenLv()
    return dormitoryCfg.levelLimit2
end

function dormitoryVoApi:getMainDialog()
    return self.mainDialog
end

function dormitoryVoApi:setMainDialog(dialog)
    self.mainDialog = dialog
end

function dormitoryVoApi:getTotalMgd(lv)
    local level = lv or self.managerLv
    local roomMgd = 0
    for i=1,8,1 do
        roomMgd = roomMgd + self:getRoomMgd(i)
    end
    if level == 0 then
        return roomMgd
    end
    return dormitoryCfg.management[level].point + roomMgd
end

function dormitoryVoApi:getManageMent()
    return dormitoryCfg.management
end

function dormitoryVoApi:getManagerLv()
    return self.managerLv
end

function dormitoryVoApi:getRewardLv()
    return self.rewardLv
end

function dormitoryVoApi:managerCanReward()
    local rewardLv = self:getRewardLv()
    for i=1,self.managerLv,1 do
        if rewardLv[i] == 0 then
            return true
        end
    end
    return false
end

function dormitoryVoApi:getManagerAttr()
    if self.managerLv == 0 then
        return {}
    end
    local data = dormitoryCfg.management[self.managerLv].attr
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getManagerAttrLv(lv)
    local data = dormitoryCfg.management[lv].attr
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getStyleList()
    return dormitoryCfg.style
end

function dormitoryVoApi:getSetNeedNum()
    return dormitoryCfg.suitNum
end

function dormitoryVoApi:getSetNeedQuality()
    return 4
end

function dormitoryVoApi:isVisit()
    return self.isVisiting
end

function dormitoryVoApi:returnSelf()
    self.isVisiting = false
end

function dormitoryVoApi:getSkill(sid)
    return dormitoryCfg.skill[sid]
end

function dormitoryVoApi:getStyleInRoom(shipType)
    local rids = {}
    local furns = {}
    for k,v in pairs(dormitoryCfg.roomUnlock) do
        if v.shipType == shipType then
            table.insert(rids,v.roomID)
        end
    end
    for k,v in pairs(rids) do
        local room1 = self.roomstate[v]
        local furn1 = room1.furniture
        for k1,v1 in pairs(furn1) do
            table.insert(furns,v1)
        end
    end
    local noStyle = true
    for k,v in pairs(furns) do
        if v ~= 0 then
            local vo = self:getFurnVoById(v)
            local cfg = self:getFurnCfgById(vo.FID)
            if cfg.quality >= 4 then
                noStyle = false
                break
            end
        end
    end
    if noStyle then
        return {}
    end
    local styleList = {}
    for k,v in pairs(furns) do
        if v ~= 0 then
            local vo = self:getFurnVoById(v)
            local cfg = self:getFurnCfgById(vo.FID)
            local style = cfg.style
            local quality = cfg.quality
            if styleList[style] == nil then
                styleList[style] = {0,0,0,0,0,0}
            end
            if styleList[style][quality] == nil then
                styleList[style][quality] = 0
            end
            styleList[style][quality] = styleList[style][quality] + 1
            for i = 1,quality-1,1 do
                styleList[style][i] = styleList[style][i] + 1
            end
        end
    end
    return styleList
end

function dormitoryVoApi:getFurnCfgById(fid)
    local list = dormitoryCfg.furniture
    return list[fid]
end
function dormitoryVoApi:getFragCfgById(fid)
    local list = dormitoryCfg.fragmentList
    return list[fid]
end

function dormitoryVoApi:getFurnLimit()
    return dormitoryCfg.furnitureLimit
end

function dormitoryVoApi:checkFurnLimit()
    return dormitoryCfg.furnitureLimit >= #self.furnbag
end

function dormitoryVoApi:getFurnVoById(fid)
    for k,v in pairs(self.furnbag) do
        if v.id == fid then
            return v
        end
    end
    return nil
end

function dormitoryVoApi:getMaxLevel()
    return dormitoryCfg.maxLevel
end

function dormitoryVoApi:getAnyVoForBookDetail(fid)
    local vo = dormitoryVo:new()
    vo:initWithData(0,{fid,0,false,nil})
    return vo
end

function dormitoryVoApi:getFurnUpCfgById(fid)
    local vo = self:getFurnVoById(fid)
    local list = dormitoryCfg.furniture
    return list[vo.FID]
end

function dormitoryVoApi:getFurnAttr(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)

    local data = cfg.attr1
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getOthersFurnAttr(fid)
    local vo = self:getOthersFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.fid)

    local data = cfg.attr1
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getFurnSpAttr(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)

    local data = G_clone(cfg.attr2)
    if cfg.quality == 6 then
        -- local cfg2 = self:getFurnUpCfgById(vo.FID)
        for k,v in pairs(data) do
            -- v = cfg2.value[vo.lv]
            v = v[vo.lv+1]
        end
    end
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getFurnAttr2(fid)
    local cfg = self:getFurnCfgById(fid)

    local data = cfg.attr1
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getFurnSpAttr2(fid)
    local cfg = self:getFurnCfgById(fid)

    local data = cfg.attr2
    if cfg.quality == 6 then
        for k,v in pairs(data) do
            v = v[1]
        end
    end
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getFurnMgd(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)
    return cfg.point
end
function dormitoryVoApi:getOthersFurnMgd(fid)
    local vo = self:getOthersFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.fid)
    return cfg.point
end


function dormitoryVoApi:getFurnMgd2(fid)
    local cfg = self:getFurnCfgById(fid)

    return cfg.point
end

function dormitoryVoApi:getAllProps()
    return self.pbag
end

function dormitoryVoApi:getPropNum(pid)
    local pNum = 0
    if self.pbag and self.pbag[pid] then
        pNum = self.pbag[pid].value
    end
    return pNum
end

function dormitoryVoApi:setPropNum(pid,num)
    if self.pbag and self.pbag[pid] then
        self.pbag[pid].value = num
    end
end

function dormitoryVoApi:addProp(pid, addNum)
    local oldNum = self:getPropNum(pid)
    if self.pbag and self.pbag[pid] then
        self.pbag[pid].value = oldNum + addNum
    elseif self.pbag then
        self.pbag[pid] = {key=pid, value=oldNum + addNum}
    else
        self.pbag = {}
        self.pbag[pid] = {key=pid, value=oldNum + addNum}
    end
end

function dormitoryVoApi:getRedYpId()
    return "p23"
end

function dormitoryVoApi:getUnlockedRoomList()
    local list = {}
    for k,v in pairs(self.roomstate) do
        if v.unlock == 2 then
            table.insert(list,k)
        end
    end
    return list
end

function dormitoryVoApi:getRoomQuality(idx)
    for k,v in pairs(dormitoryCfg.roomQuality) do
        if v.roomID == "r"..idx then
            return v
        end
    end
    return nil
end

function dormitoryVoApi:getRoomAttr(idx,lv)
    local cfg = self:getRoomQuality(idx)
    local data = {}
    for k,v in pairs(cfg.attr) do
        data[k] = v[lv]
    end
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getRoomAttrNext(idx,lv)
    local cfg = self:getRoomQuality(idx)
    local data = {}
    for k,v in pairs(cfg.attr) do
        data[k] = v[lv+1]
    end
    return self:formatAttUp(data,true)
end

function dormitoryVoApi:getRoomUpNeed(idx,lv)
    for k,v in pairs(dormitoryCfg.roomQualityUp) do
        if v.roomID == "r"..idx and lv+1 == v.qualityUp then
            return v.need
        end
    end
    return nil
end

function dormitoryVoApi:getRoomUpgradeAddPos(idx,lv)
    local cfg = self:getRoomQuality(idx)
    local numArr = cfg.furnitureNum
    if lv == #numArr then
        return false
    end
    return numArr[lv+1] > numArr[lv]
end

function dormitoryVoApi:getRoomType(idx)
    for k,v in pairs(dormitoryCfg.roomUnlock) do
        if v.roomID == "r"..idx then
            return v.shipType
        end
    end
end

function dormitoryVoApi:formatAttUp(data,nameAndPic)
	local showList = {}
	local index = 1
	local pic,name
	for k,v in pairs(data) do
		if nameAndPic == true then
			if k == "hp" or k == "maxhp" then--血量
				pic = "pro_ship_life.png"
				name = "superEquip_attUp_hp"
			elseif k == "dmg" then--攻击
				pic = "pro_ship_attack.png"
				name = "superEquip_attUp_dmg"
			elseif k == "accuracy" then--命中
				pic = "skill_01.png"
				name = "superEquip_attUp_accuracy"
			elseif k == "evade" then--机动
				pic = "skill_02.png"
				name = "superEquip_attUp_evade"
			elseif k == "crit" then--暴击
				pic = "skill_03.png"
				name = "superEquip_attUp_crit"
			elseif k == "armor" then--防护
				pic = "attributeArmor.png"
				name = "superEquip_attUp_armor"
			elseif k == "anticrit" then--装甲
				pic = "skill_04.png"
				name = "superEquip_attUp_anticrit"
			elseif k == "arp" then--击破
				pic = "attributeARP.png"
				name = "superEquip_attUp_arp"
			elseif k == "first" then--先手值
				pic = "buffIcon_firstValue.png"
				name = "property_first"
			elseif k == "critDmg" then--暴伤
				pic = "skill_110.png"
				name = "property_critDmg"
			elseif k == "decritDmg" then--韧性
				pic = "skill_111.png"
				name = "property_decritDmg"
			end
			showList[index]={k,v,pic,name}
		else
			showList[index]={k,v}
		end
		index = index + 1
	end
	return showList
end

function dormitoryVoApi:getAttUpStr(data,size)
    local fsize = 20
    if size then
        fsize = size
    end
    local nameStr = GetTTFLabel(getlocal(data[4]),fsize,false)
    local valueStr = GetTTFLabel("+"..G_getPropertyValueStr(data[1],data[2]),fsize)
    valueStr:setColor(G_ColorGreenNew)
    valueStr:setAnchorPoint(ccp(0,0.5))
    return nameStr,valueStr
end

function dormitoryVoApi:formatSpAttr(attr,sType,value,level)
    local val = value
    if level and type(value) == "table" then
        val = value[level+1]
        if val == nil then
            val = 0
        end
    end
    local valStr = G_getPropertyValueStr(attr,val,20)
    return getlocal("dormitory_spAttr"..sType,{getlocal("superEquip_attUp_"..attr),""})..valStr
end

function dormitoryVoApi:posNum(idx,lv)
    local cfg = self:getRoomQuality(idx)
    return cfg.furnitureNum[lv]
end

function dormitoryVoApi:posMaxNum(idx)
    local cfg = self:getRoomQuality(idx)
    return cfg.furnitureNum[#cfg.furnitureNum]
end

function dormitoryVoApi:posIsUnlock(pos,roomLv,idx)
    local cfg = self:getRoomQuality(idx)
    local curPosNum = cfg.furnitureNum[roomLv]
    local room = self.roomstate["r"..idx]
    if room.furniture[pos] ~= 0 then
        return true
    end
    local puted = 0
    for k,v in pairs(room.furniture) do
        if v ~= 0 then
            puted = puted + 1
        end
    end
    return puted < curPosNum
end

function dormitoryVoApi:posHasBetter(pos,idx)
    local room = self.roomstate["r"..idx]
    if room.furniture[pos] ~= 0 then
        local vo = self:getFurnVoById(room.furniture[pos])
        if vo == nil then
            if #self:getScreenedFurn(pos,0,0,false) > 0 then
                return true
            else
                return false
            end
        end
        local cfg = self:getFurnCfgById(vo.FID)
        local curQ = cfg.quality
        if curQ == 6 then
            return false
        end
        for i=curQ+1,6,1 do
            if #self:getScreenedFurn(pos,i,0,false) > 0 then
                return true
            end
        end
    else
        return #self:getScreenedFurn(pos,0,0,false) > 0
    end
end

function dormitoryVoApi:posIsFixed(pos,idx)
    local cfg = self:getRoomQuality(idx)
    for k,v in pairs(cfg.guding) do
        if pos == v then
            return true
        end
    end
    return false
end

function dormitoryVoApi:checkFreePos(pos,idx)
    local cfg = self:getRoomQuality(idx)
    local fixPos = cfg.guding
    for k,v in pairs(fixPos) do
        if pos == v then
            return true--本来就要放在固定位置
        end
    end
    local room = self.roomstate["r"..idx]
    local puted = 0
    local fixed = 0
    for k,v in pairs(room.furniture) do
        if v ~= 0 then
            puted = puted + 1
            for k1,v1 in pairs(fixPos) do
                if v1 == k then
                    fixed = fixed + 1
                end
            end
        end
    end
    if puted < 3 then
        return true--已放置家具不足3个不判断
    end
    print(puted)
    print(fixed)
    local putedFree = puted - fixed
    return putedFree < 3
end

function dormitoryVoApi:getPutedTypes(rid)
    local room = self.roomstate[rid]
    local furns = room.furniture
    local types = {}
    for k,v in pairs(furns) do
        if v ~= 0 then
            local vo = self:getFurnVoById(v)
            local cfg = self:getFurnCfgById(vo.FID)
            table.insert(types,cfg.furnitureType)
        end
    end
    return types
end

function dormitoryVoApi:getCanChooseTypeList(type)
    if type == 0 then
        local list = {getlocal("dormitory_wzbx")}
        local list1 = {}
        for i=1,10,1 do
            table.insert(list1,i)
            table.insert(list,getlocal("dormitory_furnType"..i))
        end
        return list,list1
    else
        return {getlocal("dormitory_furnType"..type)},{type}
    end
end
function dormitoryVoApi:getCanChooseQualityList()
    local list = {getlocal("dormitory_pzbx")}
    for i = 1,6,1 do
        table.insert(list,getlocal("plane2_color_"..i))
    end
    return list
end
function dormitoryVoApi:getCanChooseStyleList()
    local list = {getlocal("dormitory_fgbx")}
    for k,v in pairs(dormitoryVoApi:getStyleList()) do
        table.insert(list,getlocal("dormitory_style"..v))
    end
    return list
end

-- sortFlag 按照是否使用排序（使用中的放后面）
function dormitoryVoApi:getScreenedFurn(sel1,sel2,sel3,puted,sortFlag)
    local targetList = {}
    for k,v in pairs(self.furnbag) do
        if (sel1 == 0 or sel1 == self:getFurnCfgById(v.FID).furnitureType) and (sel2 == 0 or sel2 == math.floor(self:getFurnCfgById(v.FID).quality)) and (sel3 == 0 or sel3 == self:getFurnCfgById(v.FID).style) and (puted == nil or puted == v.isUsed) then
            table.insert(targetList,v)
        end
    end
    if sortFlag == true and #targetList > 0 then
        local function sortFunc(a,b)
            if a and b and a.room == 0 and b.room ~= 0 then
                return true
            end
        end
        table.sort(targetList,sortFunc)
    end
    return targetList
end

function dormitoryVoApi:getFurnToCost(sel1,sel3,fid)
    local targetList = {}
    local selfFID = self:getFurnVoById(fid).FID
    local have,needSelf = self:getSelfAndNeed(fid)
    local curSelf = 0
    for k,v in pairs(self.furnbag) do
        if (sel1 == 0 or sel1 == self:getFurnCfgById(v.FID).furnitureType) and (self:getFurnCfgById(v.FID).quality == 6) and (sel3 == 0 or sel3 == self:getFurnCfgById(v.FID).style) and (v.lv == 0) and v.id ~= fid then
            if selfFID == v.FID and curSelf < needSelf then
                curSelf = curSelf + 1
            else
                table.insert(targetList,v)
            end
        end
    end
    return targetList
    
end

function dormitoryVoApi:getScreenedFrag(sel1,sel2,sel3)
    local targetList = {}
    for k,v in pairs(self.fbag) do
        if (sel1 == 0 or sel1 == self:getFurnCfgById(self:getFragCfgById(k).targetID).furnitureType) and (sel2 == 0 or sel2 == math.floor(self:getFurnCfgById(self:getFragCfgById(k).targetID).quality)) and (sel3 == 0 or sel3 == self:getFurnCfgById(self:getFragCfgById(k).targetID).style) then
            table.insert(targetList,{k,v})
        end
    end
    return targetList
    
end

function dormitoryVoApi:getScreenedFurnForBook(sel1,sel2,sel3)
    local targetList = {}
    for k,v in pairs(dormitoryCfg.furniture) do
        if (sel1 == 0 or sel1 == v.furnitureType) and (sel2 == 0 or sel2 == math.floor(v.quality)) and (sel3 == 0 or sel3 == v.style) then
            table.insert(targetList,v)
            targetList[#targetList].furnitureID = k
        end
    end
    return targetList
end

-- 筛序所有某种品质的家具碎片（只有碎片的key -- {f1, f2, ……}）
function dormitoryVoApi:getAllFragmentByQuality(quality)
    local itemKeyTb = {}
    local furnitureTb = dormitoryCfg.furniture
    for k,v in pairs(dormitoryCfg.fragmentList) do
        if (quality == nil) or (furnitureTb[v.targetID].quality == quality) then
            table.insert(itemKeyTb, k)
        end
    end
    return itemKeyTb
end

function dormitoryVoApi:getBookMaxNum(style,quality)
    for k,v in pairs(dormitoryCfg.furnitureBook) do
        if v.style == style and v.quality == quality then
            return v.styleMax
        end
    end
    return 0
end

function dormitoryVoApi:getAllAttr(style,quality)
    for k,v in pairs(dormitoryCfg.furnitureBook) do
        if v.style == style and v.quality == quality then
            return self:formatAttUp(v.attr,true)
        end
    end
    return {}
end

function dormitoryVoApi:getLightedNum(style,quality)
    local num = 0
    for k,v in pairs(self.history) do
        local cfg = self:getFurnCfgById(v)
        if cfg.style == style and cfg.quality == quality then
            num = num+1
        end
    end
    return num
end

function dormitoryVoApi:getSetEffect(style,num)
    local cfg = dormitoryCfg.furnitureSet[style]
    local result = {}
    for k,v in pairs(cfg) do
        if v.needNum == num then
            table.insert(result,v)
        end
    end
    return result
end

function dormitoryVoApi:getFurnInRoom(fid,size,free)
    local vo = self:getFurnVoById(fid)
    if vo == nil then
        return nil
    end
    local cfg = self:getFurnCfgById(vo.FID)
    local bgPic = "dormitory_furnBg"..math.floor(cfg.quality)..".png"
    if free then
        bgPic = "dormitory_furnBg2_"..math.floor(cfg.quality)..".png"
    end

    --todo:按品质区分背景和左上信息是否显示

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgPic,CCRect(30,30,1,1),function ()
        
    end)
    bkg:setContentSize(size)
    
    -- bkg:setScale(2.3)
    local bgSize = size

    local icon = G_addSp(bkg,ccp(bgSize.width/2,bgSize.height/2),cfg.picId,{anchorCcp=ccp(0.5,0.5),childNum=1})
    -- icon:setScale(0.42)

    -- G_addLb(bkg,ccp(bgSize.width/2,20),getlocal("dormitory_furnType"..cfg.furnitureType),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- local posTb = {
    --     ccp(bgSize.width/2-33,bgSize.height/2-5),
    --     ccp(bgSize.width/2-33,bgSize.height/2-30),
    -- }
    -- for k,v in pairs(self:getFurnAttr(fid)) do
    --     if posTb[k] == nil then
    --         break
    --     end
    --     local nameStr,valueStr = self:getAttUpStr(v)
    --     nameStr:setPosition(posTb[k].x,posTb[k].y)
    --     -- nameStr:setScale(0.42)
    --     bkg:addChild(nameStr,2)
    --     valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.42,posTb[k].y)
    --     -- valueStr:setScale(0.42)
    --     bkg:addChild(valueStr,2)
    --     -- G_addLb(bkg,posTb[k],dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),scale=0.42})
    -- end

    -- G_addLb(bkg,ccp(bgSize.width/2-52,bgSize.height/2-55),getlocal("dormitory_mgd",{dormitoryVoApi:getFurnMgd(fid)}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    return bkg
end

function dormitoryVoApi:getOthersFurnVoById(fid)
    print(fid)
    for k,v in pairs(self.othersFurn) do
        -- print(k)
        if k == fid then
            return v
        end
    end
    return nil
end

function dormitoryVoApi:getFurnInRoom2(fid,size,free)
    local vo = self:getOthersFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.fid or vo[1])
    local bgPic = "dormitory_furnBg"..math.floor(cfg.quality)..".png"
    if free then
        bgPic = "dormitory_furnBg2_"..math.floor(cfg.quality)..".png"
    end

    --todo:按品质区分背景和左上信息是否显示

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgPic,CCRect(30,30,1,1),function ()
        
    end)
    
    bkg:setContentSize(size)
    local bgSize = size

    local icon = G_addSp(bkg,ccp(bgSize.width/2,bgSize.height/2),cfg.picId,{anchorCcp=ccp(0.5,0.5),childNum=1})

    -- local posTb = {
    --     ccp(bgSize.width/2-33,bgSize.height/2-5),
    --     ccp(bgSize.width/2-33,bgSize.height/2-30),
    -- }
    -- for k,v in pairs(self:getOthersFurnAttr(fid)) do
    --     if posTb[k] == nil then
    --         break
    --     end
    --     local nameStr,valueStr = self:getAttUpStr(v)
    --     nameStr:setPosition(posTb[k].x,posTb[k].y)
    --     bkg:addChild(nameStr,2)
    --     valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.42,posTb[k].y)
    --     bkg:addChild(valueStr,2)
    --     -- G_addLb(bkg,posTb[k],dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),scale=0.42})
    -- end

    -- G_addLb(bkg,ccp(bgSize.width/2-45,bgSize.height/2-55),getlocal("dormitory_mgd",{dormitoryVoApi:getOthersFurnMgd(fid)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    return bkg
end

function dormitoryVoApi:getFurnInDetail(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)

    local colorList = {"gray","green","blue","purple","orange","red"}
    local bgPic = "iconBg_"..colorList[math.floor(cfg.quality)]..".png"
    local bkg = LuaCCSprite:createWithSpriteFrameName(bgPic,function ()

    end)
    local bgSize = bkg:getContentSize()

    local icon = G_addSp(bkg,ccp(bgSize.width/2,bgSize.height/2),cfg.iconId,{anchorCcp=ccp(0.5,0.5)})

    return bkg
end

function dormitoryVoApi:getFurnInDetail2(fid)
    local cfg = self:getFurnCfgById(fid)
    local colorList = {"gray","green","blue","purple","orange","red"}
    local bgPic = "iconBg_"..colorList[math.floor(cfg.quality)]..".png"
    local bkg = LuaCCSprite:createWithSpriteFrameName(bgPic,function ()
        
    end)
    local bgSize = bkg:getContentSize()

    local icon = G_addSp(bkg,ccp(bgSize.width/2,bgSize.height/2),cfg.iconId,{anchorCcp=ccp(0.5,0.5)})

    return bkg
end

function dormitoryVoApi:getFurnWhenSelect(fid,cb,noYfz,noLv)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)
    local colorList = {"gray","green","blue","purple","orange","red"}
    local bgPic = "iconBg_"..colorList[math.floor(cfg.quality)]..".png"
    local bkg = LuaCCSprite:createWithSpriteFrameName(bgPic,function ()
        if cb then
            cb()
        end
    end)
    local icon = G_addSp(bkg,ccp(50,50),cfg.iconId,{anchorCcp=ccp(0.5,0.5)})
    if cfg.shipType then
        G_addSp(bkg,ccp(10,90),"dormitory_shipType"..cfg.shipType..".png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
    end
    if cfg.quality == 6 and vo.lv > 0 and noLv==nil then
        G_addSp(bkg,ccp(85,85),"dormitory_lv"..vo.lv..".png",{anchorCcp=ccp(0.5,0.5)})
    end

    if vo and vo.isUsed == true and noYfz==nil then
        G_addSp(bkg,ccp(50,13),"dormitory_yfzdi.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(bkg,ccp(50,13),getlocal("dormitory_yfz"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    return bkg
end

function dormitoryVoApi:getFurnInBook(fid,cb)
    local cfg = self:getFurnCfgById(fid)
    local colorList = {"gray","green","blue","purple","orange","red"}
    local bgPic = "iconBg_"..colorList[math.floor(cfg.quality)]..".png"
    local bkg = LuaCCSprite:createWithSpriteFrameName(bgPic,function ()
        if cb then
            cb()
        end
    end)
    local icon = G_addSp(bkg,ccp(50,50),cfg.iconId,{anchorCcp=ccp(0.5,0.5)})
    if cfg.shipType then
        G_addSp(bkg,ccp(10,90),"dormitory_shipType"..cfg.shipType..".png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    end
    return bkg
end

function dormitoryVoApi:haveFurn(fid)
    for k,v in pairs(self.history) do
        if v == fid then
            return true
        end
    end
    return false
end

function dormitoryVoApi:getFurnNum(fid)
    local num = 0
    for k,v in pairs(self.furnbag) do
        if v == fid then
            num = num+1
        end
    end
    return num
end

function dormitoryVoApi:getFragNum(fid)
    return self.fbag and self.fbag[fid] or 0
end

function dormitoryVoApi:getFragCfg(fid)
    return dormitoryCfg.fragmentList[fid]
end

function dormitoryVoApi:getAllRoomState()
    return self.roomstate
end

function dormitoryVoApi:getRoomState(rid)
    return self.roomstate[rid]
end

function dormitoryVoApi:getSelfAndNeed(fid,selected)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)

    local have = 0
    print(vo.FID)
    for k,v in pairs(self.furnbag) do
        print(v.FID)
        print(v.lv)
        if v.FID == vo.FID and v.lv == 0 then
            have = have+1
        end
    end
    have = math.max(have-1,0)--去掉要强化的家具自己
    if selected ~= nil then
        for k,v in pairs(selected) do
            local vo1 = self:getFurnVoById(v)
            if vo1.FID == vo.FID then
                have = have-1
            end
        end
    end

    local need = dormitoryCfg.furniture[vo.FID].costSelf[vo.lv+1]
    if need == nil then
        need = 0
    end
    return have,need
end

function dormitoryVoApi:getNeedOther(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)

    local need = dormitoryCfg.furniture[vo.FID].costNum[vo.lv+1]
    if need == nil then
        need = 0
    end
    
    return need
end

function dormitoryVoApi:getRoomUnlockByRID(rid)
    for k,v in pairs(dormitoryCfg.roomUnlock) do
        if v.roomID == rid then
            return v
        end
    end
end
function dormitoryVoApi:getRoomUnlockByIDX(idx)
    for k,v in pairs(dormitoryCfg.roomUnlock) do
        if v.index == idx then
            return v
        end
    end
end

function dormitoryVoApi:getDaoXuIdx(idx)
    return 9-idx
end

function dormitoryVoApi:showRooms(parent,layerNum,uid,rooms,dialog,furns)
    self.timeLbList = {}
    local lockList = {}
    local lock2List = {}
    if furns then
        self.othersFurn = furns
    end
    local cb1 = function(cell,idx,cellH)
        local rid = self:getRoomUnlockByIDX(self:getDaoXuIdx(idx+1)).roomID
        local room = rooms[rid]
        local roomUnlockCfg = self:getRoomUnlockByRID(rid)
        if roomUnlockCfg.roomType == 2 and self.roomstate[roomUnlockCfg.preRoom].maxpoint >= roomUnlockCfg.unlockPoint and room.unlock == 0 then
            room.unlock = 3
        end
        G_addSp(cell,ccp(310,105),"dormitory_roomDi"..(self:getDaoXuIdx(idx+1))..".png",{anchorCcp=ccp(0.5,0.5),scale=0.69,isGray=room.unlock~=2})
        local gotoRoom = function()
            print("点击前往房间")
            -- if self.isMoved then
            --     print("处于移动状态")
            --     do return end
            -- end
            local tv = self.roomTv
            if self.isVisiting == true then
                tv = self.roomTv2
            end
            if self and tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if room.unlock == 0 then
                    print("房间未解锁")
                    if uid == nil then
                        if self:getRoomCanUnlock(rid) then
                            local cb = function(fn,data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true then
                                    self:onRefreshData(sData.data.dormitory)
                                    room.time = roomUnlockCfg.unlockTime or 0
                                    room.unlock = 1
                                    if lockList[self:getDaoXuIdx(idx+1)] then
                                        lockList[self:getDaoXuIdx(idx+1)]:setVisible(false)
                                    end
                                    if self.timeLbList[self:getDaoXuIdx(idx+1)] then
                                        self.timeLbList[self:getDaoXuIdx(idx+1)]:setVisible(true) 
                                    end
                                end
                            end
                            socketHelper:dormitory_unlock(roomUnlockCfg.roomID,cb)
                        end
                    else
    
                    end
                else
                    if room.unlock == 1 then
                        print("房间正在解锁")
                        G_showTipsDialog(getlocal("dormitory_wjs"))
                    elseif room.unlock == 2 then
                        print("房间已经解锁，进入房间")
                        self:gotoRoom(RemoveFirstChar(roomUnlockCfg.roomID),layerNum+1,CCSizeMake(640,780),dialog,uid==nil,self:getDaoXuIdx(idx+1))
                    elseif room.unlock == 3 then
                        print("房间解锁倒计时结束，完成解锁")
                        if uid == nil then
                            local cb = function(fn,data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true then
                                    self:onRefreshData(sData.data.dormitory)
                                    -- room.time = roomUnlockCfg.unlockTime or 0
                                    -- room.unlock = 2
                                    -- if lock2List[self:getDaoXuIdx(idx+1)] then
                                    --     lock2List[self:getDaoXuIdx(idx+1)]:setVisible(false)
                                    -- end
                                    local resetFunc = function ()
                                        self:resetRooms()
                                    end
                                    G_addOneEff(cell,ccp(0,0),11,"dormitory_sweepEff",{anchorCcp=ccp(0,0),scale=2,isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE},callBack=resetFunc})
                                end
                            end
                            socketHelper:dormitory_unlock(roomUnlockCfg.roomID,cb)
                        else
                            
                        end
                    end
                end
                -- return self:close()
            end
        end
        G_addSp(cell,ccp(0,cellH-5),"dormitory_roomIdBg.png",{anchorCcp=ccp(0,1)})
        local roomSp = G_addScale9Sp(cell,ccp(310,105),"dormitory_room"..room.quality..".png",CCRect(5,5,1,1),CCSizeMake(620,206),{anchorCcp=ccp(0.5,0.5),callFun = gotoRoom,childNum=4})
        roomSp:setTouchPriority(-(layerNum-1)*20-2)
        G_addLb(cell,ccp(15,cellH-5),""..(100*(self:getDaoXuIdx(idx+1))+1),22,{anchorCcp=ccp(0,1)})
        local lock = G_addSp(cell,ccp(310,105),"dormitory_unlock.png",{anchorCcp=ccp(0.5,0.5),childNum=2})
        if room.unlock ~= 0 then
            lock:setVisible(false)
        end
        lockList[self:getDaoXuIdx(idx+1)] = lock
        local lock2 = G_addSp(cell,ccp(310,105),"dormitory_unlock2.png",{anchorCcp=ccp(0.5,0.5),childNum=2})
        if room.unlock ~= 3 then
            lock2:setVisible(false)
        end
        lock2List[self:getDaoXuIdx(idx+1)] = lock2
        local timeLb = G_addLb(cell,ccp(310,105),getlocal("dormitory_sgz",{self:formatTime(roomUnlockCfg.unlockTime or 0)}),18,{anchorCcp=ccp(0.5,0.5),childNum=3})
        if room.unlock ~= 1 then
            timeLb:setVisible(false)
        end
        if room.unlock == 2 then
            self:addRoomAnim(cell,self:getDaoXuIdx(idx+1),0.7,4)
            self:addRoomFurn(cell,RemoveFirstChar(roomUnlockCfg.roomID),rooms)
        end
        if self.isVisiting == false then
            self.timeLbList[self:getDaoXuIdx(idx+1)] = timeLb
        end

        if self.isVisiting == true and self.sweeping == true then
            local delayTime = CCDelayTime:create(0.3*idx)
            local effFunc = CCCallFunc:create(function ()
                G_addOneEff(cell,ccp(0,0),11,"dormitory_sweepEff",{anchorCcp=ccp(0,0),scale=2,isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
                self.sweeping = false
            end)
            local seq = CCSequence:createWithTwoActions(delayTime,effFunc)
            cell:runAction(seq)
        end
    end

    local cb2 = function(isMoved)
        self.isMoved = isMoved
    end
    if self.isVisiting then
        self.roomTv2 = G_addTv(parent,ccp(10,140),layerNum,CCSizeMake(620,G_SH-556),cb1,cb2,210,8,{anchorCcp=ccp(0,0),childNum=0,noBound=true})
        self.roomTv2:recoverToRecordPoint(CCPointMake(0,0))
    else
        self.roomTv = G_addTv(parent,ccp(10,140),layerNum,CCSizeMake(620,G_SH-556),cb1,cb2,210,8,{anchorCcp=ccp(0,0),childNum=0,noBound=true})
        self.roomTv:recoverToRecordPoint(CCPointMake(0,0))
    end

end

function dormitoryVoApi:addRoomAnim(parent,index,scale,initY)
    local picStr1 = "dormitory_man_walk"
    local picStr2 = "dormitory_man_wait"
    local picNum = 33
    if index % 2 == 0 then
        picStr1 = "dormitory_woman_walk"
        picStr2 = "dormitory_woman_wait"
        picNum = 33
    end

    math.randomseed(tostring(os.time()*index):reverse():sub(1, 6))
    local randNum = math.random(-400,400)
    local curPos
    if not initY then
        initY = 0
    end
    if randNum<0 then
        curPos = ccp(50,initY)
    else
        curPos = ccp(590,initY)
    end

    local realScale = scale or 1
    local animSp = G_addSp(parent,curPos,picStr2.."1.png",{anchorCcp=ccp(0.5,0),childNum=6})
    animSp:setScale(realScale)
    -- local walkAnim = G_getImageSequenceAnimate(picStr1,1,picNum,0.1,true)
    -- local waitAnim = G_getImageSequenceAnimate(picStr2,1,picNum,0.1,true)
    local func1,func2
    func1 = function()
        local randNum = math.random(math.max(-400,50-curPos.x),math.min(400,590-curPos.x))
        if randNum< 0 then
            animSp:setScaleX(-1*realScale)
        else
            animSp:setScaleX(1*realScale)
        end
        local function runWalk()
            local walkAnim = G_getImageSequenceAnimate(picStr1,1,picNum,0.05,true)
            animSp:runAction(walkAnim)
        end
        -- local walk = CCCallFunc:create(function ()
        --     walkAnim = G_getImageSequenceAnimate(picStr1,1,picNum,0.05,true)
        --     animSp:runAction(walkAnim)
        -- end)
        local moveCb = CCCallFunc:create(function ()
            animSp:stopAllActions()
            func2()
        end)
        local move = CCMoveBy:create(math.abs(randNum/40),CCPointMake(randNum,0))
        local seq = CCSequence:createWithTwoActions(move,moveCb)
        -- animSp:runAction(walk)
        runWalk()
        animSp:runAction(seq)
        -- local spawn = CCSpawn:createWithTwoActions(seq,walk)
        -- animSp:runAction(spawn)
    end
    func2 = function()
        curPos.x = animSp:getPositionX()
        local randNum = math.random(0,6)
        local function runWait()
            local waitAnim = G_getImageSequenceAnimate(picStr2,1,picNum,0.05,true)
            animSp:runAction(waitAnim)
        end
        -- local wait = CCCallFunc:create(function ()
        --     local waitAnim = G_getImageSequenceAnimate(picStr2,1,picNum,0.05,true)
        --     animSp:runAction(waitAnim)
        -- end)
        local waitCb = CCCallFunc:create(function ()
            animSp:stopAllActions()
            func1()
        end)
        local delayTime = CCDelayTime:create(randNum)
        local seq = CCSequence:createWithTwoActions(delayTime,waitCb)
        runWait()
        animSp:runAction(seq)
        -- local spawn = CCSpawn:createWithTwoActions(wait,seq)
        -- animSp:runAction(spawn)
    end
    func1()
end

function dormitoryVoApi:addRoomFurn(parent,idx,rooms)
    local furn = self.roomstate["r"..idx].furniture
    if self.isVisiting and rooms then
        furn = rooms["r"..idx].furniture
    end
    local posTb = {
        ccp(451,300-56),
        ccp(423,300-243),
        ccp(544,300-254),
        ccp(346,300-245),
        ccp(835,300-182),
        ccp(636,300-79),
        ccp(220,300-241),
        ccp(698,300-213),
        ccp(62,300-211),
        ccp(225,300-103),
    }
    if idx == 4 or idx == 6 then
        posTb = {
            ccp(398,300-56),
            ccp(423,300-243),
            ccp(669,300-254),
            ccp(346,300-245),
            ccp(529,300-182),
            ccp(792,300-79),
            ccp(220,300-241),
            ccp(822,300-213),
            ccp(62,300-211),
            ccp(193,300-103),
        }
    end
    local sizeTb = {
        CCSizeMake(137,101),
        CCSizeMake(84,102),
        CCSizeMake(150,80),
        CCSizeMake(62,97),
        CCSizeMake(123,225),
        CCSizeMake(91,96),
        CCSizeMake(182,106),
        CCSizeMake(150,162),
        CCSizeMake(124,156),
        CCSizeMake(137,160),
    }
    for k,v in pairs(furn) do
        if v ~= 0 then
            local vo
            if self.isVisiting then
                vo = self:getOthersFurnVoById(v)
            else
                vo = self:getFurnVoById(v)
            end
            if vo ~= nil then
                local cfg = self:getFurnCfgById(vo.FID or vo[1])
                local scale = 0.69
                G_addSp(parent,ccp(posTb[k].x*scale,posTb[k].y*scale),cfg.picId,{anchorCcp=ccp(0.5,0.5),scale=scale,childNum=3})
            end
        end
    end
end

function dormitoryVoApi:resetRooms()
    local recordPoint=self.roomTv:getRecordPoint()
    self.roomTv:reloadData()
    self.roomTv:recoverToRecordPoint(recordPoint)
end

function dormitoryVoApi:resetTime()
    for k,v in pairs(self.timeLbList) do
        if self.roomstate["r"..k].unlock == 1 then
            local time = self.roomstate["r"..k].et-base.serverTime
            if self.roomstate["r"..k].et == 0 then
                time = self:getRoomUnlockByIDX(k).unlockTime or 0
            end
            self.timeLbList[k]:setString(getlocal("dormitory_sgz",{self:formatTime(time)}))
            if time <= 0 then
                self.roomstate["r"..k].unlock = 3
                self:resetRooms()
            end
        end
    end
end

function dormitoryVoApi:getRoomMgd(idx)
    local mgd = self:getRoomQuality(idx).point[self.roomstate["r"..idx].quality]
    if self.roomstate["r"..idx].unlock ~= 2 then
        return 0
    end
    if self.roomstate["r"..idx].furniture then
        for k,v in pairs(self.roomstate["r"..idx].furniture) do
            if v ~= 0 then
                local vo = self:getFurnVoById(v)
                local cfg = self:getFurnCfgById(vo.FID)
                mgd = mgd + cfg.point
            end
        end
    end
    return mgd
end

function dormitoryVoApi:getRoomCanUnlock(idx)
    local cfg = self:getRoomUnlockByRID(idx)
    if idx == "r5" then
        return true
    elseif cfg.roomType == 2 then
        if self.roomstate[cfg.preRoom].maxpoint >= cfg.unlockPoint then
            return true
        else
            G_showTipsDialog(getlocal("dormitory_needQzfjMgd",{cfg.unlockPoint,getlocal("dormitory_room"..self:getRoomUnlockByRID(cfg.preRoom).index)}))
            return false
        end
    else
        if self.roomstate[cfg.preRoom].unlock == 2 then
            return true
        else
            G_showTipsDialog(getlocal("dormitory_needQzfjJs",{getlocal("dormitory_room"..self:getRoomUnlockByRID(cfg.preRoom).index)}))
            return false
        end
    end
end

function dormitoryVoApi:getMaxVisitNum()
    return dormitoryCfg.visitNum
end

function dormitoryVoApi:getTodayVisitNum()
    return self.sweepTimes
end

function dormitoryVoApi:getVisitList()
    local data = {}
    for i=1,20,1 do
        table.insert(data,{name="玩家名字七个字",state=i%3,uid=111})
    end
    return data
end

function dormitoryVoApi:getSweepLog()
    local data = {}
    for i=1,20,1 do
        table.insert(data,{name="玩家名字七个字",roomIdx=i%8+1,time=base.serverTime-(20-i)*1000,reward={p={{p6161=5,index=5}}}})
    end
    return data
end

function dormitoryVoApi:getOthersRoomState(uid)
    local data = {}
    for i=1,8,1 do
        data[i] = {unlock=0,quality=1,furn={nil,nil,nil,nil,nil},time=0}
    end
    data[1].unlock = 2
    return data
end

function dormitoryVoApi:addSweepEffect()
    self.sweeping = true
    self.roomTv2:reloadData()
end

function dormitoryVoApi:addLvUpEffect(parent,pos)
    G_addOneEff(parent,pos,10,"dormitory_lvupEff",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA, GL_ONE}})
end

function dormitoryVoApi:getFjResult(fid)
    local vo = self:getFurnVoById(fid)
    local cfg = self:getFurnCfgById(vo.FID)
    if cfg.quality == 6 and vo.lv > 0 then
        for k,v in pairs(dormitoryCfg.chaijie2) do
            if v.level == vo.lv then
                local result = G_clone(v.chaijieR)
                local Fself = {}
                Fself[vo.FID] = v.self
                Fself.index = 2
                table.insert(result.dmt,Fself)
                return result
            end
        end
        return {}
    else
        local result = dormitoryCfg.chaijie1["q"..math.floor(cfg.quality)].chaijieR
        return result
    end

end

function dormitoryVoApi:getYjFjResult(types)
    local result = {}
    for k,v in pairs(types) do
        if v == 1 then
            local len = #self:getScreenedFurn(0,k,0,false)
            local item = FormatItem(dormitoryCfg.chaijie1["q"..k].chaijieR)
            for k1,v1 in pairs(item) do
                v1.num = v1.num * len
                local had = false
                for k2,v2 in pairs(result) do
                    if v2.key == v1.key then
                        had = true
                        v2.num = v2.num + v1.num
                        break
                    end
                end
                if had == false and len ~= 0 then
                    table.insert(result,v1)
                end
            end
        end
    end
    return result
end

function dormitoryVoApi:getStyleNum(style)
    local num = 0
    for k,v in pairs(self.history) do
        local cfg = self:getFurnCfgById(v)
        if cfg.style == style then
            num = num+1
        end
    end
    return num
end

function dormitoryVoApi:getStyleTotalNum(style)
    local num = 0
    for k,v in pairs(dormitoryCfg.furniture) do
        if v.style == style then
            num=num+1
        end
    end
    return num
end

function dormitoryVoApi:getDispatchState()
    return self.dispatchstate
end

function dormitoryVoApi:getTroops(k)
    return self.troops[k]
end

function dormitoryVoApi:getEnough(k)
    return self.enoughs[k]
end

function dormitoryVoApi:getChooseTime()
    return self.chooseTime
end

function dormitoryVoApi:getQueue(kid)
    return self.dispatchstate[kid]
end

function dormitoryVoApi:getChooseCd()
    return dormitoryCfg.costCd
end

function dormitoryVoApi:getDispatchCfg(type,level)
    return dormitoryCfg.dispatch[type][level]
end

function dormitoryVoApi:getAcceNeed(time)
    local accTime = dormitoryCfg.accTime
    local times = self.acceTimes
    if times == nil then
        times = 0
    end
    if times > dormitoryCfg.costN then
        times = dormitoryCfg.costN
    end
    local basePrice = math.ceil((time - base.serverTime)/accTime)
    local price = math.ceil(basePrice*math.pow(dormitoryCfg.multiple,times))
    return price
end

function dormitoryVoApi:isDispatching()
    for k,v in pairs(self.dispatchstate) do
        if v.state > 0 then
            return true
        end
    end
    return false
end

function dormitoryVoApi:dispatchDone()
    if self.dispatchstate == nil then
        return false
    end
    for k,v in pairs(self.dispatchstate) do
        if v.state == 2 then
            return true
        end
    end
    return false
end

function dormitoryVoApi:formatTime(time)
    local hour = math.floor(time/3600)
    time = time%3600
    local minute = math.floor(time/60)
    time = time%60
    local second = time
    if hour<10 then
        hour = "0"..hour
    end
    if minute < 10 then
        minute = "0"..minute
    end
    if second < 10 then
        second = "0"..second
    end
    return hour..":"..minute..":"..second
end

function dormitoryVoApi:getTotalAttr()
    return self.allAttr
end
function dormitoryVoApi:getTotalSpAttr()
    return self.allSpAttr
end

-- 判断系统是否解锁
function dormitoryVoApi:checkSysOpen()
    local isOpen = false
	if playerVoApi:getPlayerLevel() >= self:getOpenLv() and self:isOpen() == true then
        isOpen = true
    end
    return isOpen
end

function dormitoryVoApi:getSendTimes()
    return self.sendTimes
end

function dormitoryVoApi:get3Times()
    return dormitoryCfg.cost3time
end

function dormitoryVoApi:showMainDialog(layerNum, callBack)

    if self:isOpen() == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),28)
        do return end 
    end

    if playerVoApi:getPlayerLevel() < self:getOpenLv() then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getOpenLv()}),28)
        do return end 
    end
    
    local function showDialog()
        require("luascript/script/game/scene/gamedialog/dormitory/dormitoryMainDialog")
        local td = dormitoryMainDialog:new(false)
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("dormitory_title"), true, layerNum)
        sceneGame:addChild(dialog,layerNum)
        self.mainDialog = dialog
        if callBack then
            callBack()
        end
    end
    self:refreshData(showDialog)
end

function dormitoryVoApi:showRewardPreview(layerNum,size,parent)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryLvUpRewardDialog")
    local td = dormitoryLvUpRewardDialog:new()
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:showLvUpDialog(layerNum,size,parent)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryGlssjDialog")
    local td = dormitoryGlssjDialog:new()
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:gotoRoom(idx,layerNum,size,parent,isMine,num)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryRoomDialog")
    local td = dormitoryRoomDialog:new(idx,isMine,num)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:showVisitDialog(layerNum,size,parent)
    local cb1 = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local vList = sData.data.list
            local cb2 = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    local logList = sData.data.visiteddata
                    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryVisitDialog")
                    local td = dormitoryVisitDialog:new()
                    local dialog = td:init(layerNum,size,parent,vList,logList)
                    sceneGame:addChild(dialog,layerNum) 
                end
            end
            socketHelper:dormitory_sweepLog(cb2)
        end
    end
    socketHelper:dormitory_visitList(cb1)
end

function dormitoryVoApi:showSelectFurn(layerNum,size,parent,type,rid,pos)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitorySelectPutDialog")
    local td = dormitorySelectPutDialog:new(type,rid,pos)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showSelectCost(layerNum,size,parent,fid)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitorySelectCostDialog")
    local td = dormitorySelectCostDialog:new(fid)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showFurnDetail(layerNum,size,parent,fid,source,rid,pos)
    if source == 7 then
        require("luascript/script/game/scene/gamedialog/dormitory/dormitoryFurnDetail2Dialog")
        local td = dormitoryFurnDetail2Dialog:new(fid)
        local dialog = td:init(layerNum,size,parent)
        sceneGame:addChild(dialog,layerNum) 
    else
        require("luascript/script/game/scene/gamedialog/dormitory/dormitoryFurnDetailDialog")
        local td = dormitoryFurnDetailDialog:new(fid,source,rid,pos)
        local dialog = td:init(layerNum,size,parent)
        sceneGame:addChild(dialog,layerNum) 
    end
end

function dormitoryVoApi:showCompose(layerNum,size,parent,fid)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryComposeDialog")
    local td = dormitoryComposeDialog:new(fid)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showDispatchDialog(layerNum,mainDialog)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryDispatchDialog")
    local td = dormitoryDispatchDialog:new(mainDialog)
    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("dormitory_dispatch_title"), true, layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:gotoOthersDormitory(layerNum,uid,sweeped)
    self.isVisiting = true
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryMainDialog")
    local td = dormitoryMainDialog:new(true,uid,sweeped)
    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("dormitory_title"), true, layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:showBook(layerNum,size,parent)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryBookDialog")
    local td = dormitoryBookDialog:new()
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showWareDialog(layerNum)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryWareDialog")
    local td = dormitoryWareDialog:new(false)
    local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("dormitory_ware_title"), true, layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function dormitoryVoApi:showFj(layerNum,size,parent,fid)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryFjDialog")
    local td = dormitoryFjDialog:new(fid)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end
function dormitoryVoApi:showYjfj(layerNum,size,parent)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryYjfjDialog")
    local td = dormitoryYjfjDialog:new()
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showStyle(layerNum,size,parent,style)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryStyleDialog")
    local td = dormitoryStyleDialog:new(style)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showSelectShip(layerNum,size,parent,kid,quality,troop,enough)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitorySelectShipDialog")
    local td = dormitorySelectShipDialog:new(kid,quality,troop,enough)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

function dormitoryVoApi:showLoseShip(layerNum,size,parent,kid,troop,reward)
    require("luascript/script/game/scene/gamedialog/dormitory/dormitoryLoseShipDialog")
    local td = dormitoryLoseShipDialog:new(kid,troop,reward)
    local dialog = td:init(layerNum,size,parent)
    sceneGame:addChild(dialog,layerNum) 
end

-- -- 请求初始化数据
function dormitoryVoApi:refreshData(callBack,checkInit)
    local function reqCallFunc(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.dormitory then
            self:onRefreshData(sData.data.dormitory)
            if callBack then
                callBack()
            end
        end
    end
    if checkInit == true and self.initTime ~= nil then
        if callBack then
            callBack()
        end
    else
        socketHelper:dormitory_get(reqCallFunc)
    end
end

-- 回收循环宝箱小界面
function dormitoryVoApi:showDispatchBoxSD(layerNum,parent,closeCallFunc)
    require "luascript/script/game/scene/gamedialog/dormitory/dormitoryDispatchBoxSD"
    local td = dormitoryDispatchBoxSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("dormitory_boxTitle"), width = 530, height = 590, closeCallBack=closeCallFunc}
    td:init(initData)
end

function dormitoryVoApi:getDispatchRewardLv(key)
    local dispatchState = self:getDispatchState()[key]
    return dispatchState.quality
end

function dormitoryVoApi:getDispatchBoxScoreKey()
    return dormitoryCfg.boxPoint
end

function dormitoryVoApi:getDispatchBoxScoreNum()
    return self:getPropNum(self:getDispatchBoxScoreKey())
end

-- 当前可领取宝箱的id
function dormitoryVoApi:getDispatchCurBox()
    if self.dispatchBoxIdx == nil then
        self.dispatchBoxIdx = 0
    end
    local boxKey = dormitoryCfg.boxLoading[1][self.dispatchBoxIdx + 1] or dormitoryCfg.boxLoading[1][1]
    local needScore = dormitoryCfg.boxLoading[2][self.dispatchBoxIdx + 1] or dormitoryCfg.boxLoading[2][1]
    return boxKey, needScore
end

function dormitoryVoApi:getDispatchItem(key,num)
    local tmp = {dmt={{[key]=num, index=1}}}
    return FormatItem(tmp,nil,true)[1]
end

function dormitoryVoApi:checkDispatchBoxCanOpen()
    local boxKey, needScore = self:getDispatchCurBox()
    if self:getDispatchBoxScoreNum() >= needScore then
        return true
    end
    for i = 1, 5, 1 do
        local boxKey = "b" .. i
        if self:getPropNum(boxKey) > 0 then
            return true
        end
    end
    return false
end