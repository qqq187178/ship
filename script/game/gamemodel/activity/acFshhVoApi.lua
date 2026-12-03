acFshhVoApi = {}

function acFshhVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("fshh")
    return self.vo
end

function acFshhVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acFshhVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

--是否有可领奖的
function acFshhVoApi:canReward()
    local able = false
    local extraAble = self:boxCanReward()  --宝箱进度奖励
    if extraAble then
        able = true
    end

    local taskAble = self:getTaskRedPoint()   --任务奖励
    if taskAble then
        able = true
    end

    local chargeAble = self:isGetChargeReward()   --累计充值奖励
    if chargeAble then
        able = true
    end

    return able
end

function acFshhVoApi:isBegin()
    local able = false
	if self.vo and acFshhVoApi:getShipData() and SizeOfTable(acFshhVoApi:getShipData()) > 0 then
        able = true
    end
    return able
end


function acFshhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFshhVoApi:isFree()
	if self:isToday()==true then
        if self.vo and self.vo.f and self.vo.f > 0 then
            return true
        else
            return false
        end
    else
        return true
    end
end

-- function acFshhVoApi:isFree()
--     local able = false
-- 	if self.vo and self.vo.f and self.vo.f > 0 then
--         able = true
--     end
--     return able
-- end

function acFshhVoApi:getSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList[1]) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.index
        local state = self:checkTaskState(value.index)
        if state == 1 then
            tempData.sort = 200
        elseif state == 2 then
            tempData.sort = 300
        elseif state == 3 then
            tempData.sort = 100
        end
        temp[#temp+ 1] = tempData
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.sortIndex < t2.sortIndex
        end
    end)
    return temp
end

function acFshhVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

--任务状态 1未完成 2 已完成未领取 3已领取 
function acFshhVoApi:checkTaskState(id)
    local tab = 1
    local cur = 0
    local vo = self:getAcVo()
  
    if not vo.tk then 
        return 1,cur
    end

    local cfg =  vo.acCfg.taskList[tab]
    local curTask = cfg[id]
    if not curTask then
        return 1,cur
    end
   
    local max = curTask.value
    if curTask.task == "fshh1" then
        if vo.tk["fshh1"] and vo.tk["fshh1"]["t" ..curTask.shipType] then
            cur = vo.tk["fshh1"]["t" ..curTask.shipType]
        end
    else
        if vo.tk[curTask.task] then
            cur = vo.tk[curTask.task]
        end
    end

    local stask = vo.task and vo.task[tab]
    if stask and G_table_contains(stask,id) then
        return 3,cur
    end

    if cur < max then
        return 1,cur
    else
        return 2,cur
    end
end


function acFshhVoApi:getBoxTaskState(index)
    if not self.vo.task then 
        return false
    end
    if self.vo.task[2] == nil then
        return false
    end
    local stask = self.vo.task[2]
    if G_table_contains(stask,index) then
        return true
    end
    return false
end

function acFshhVoApi:getPreRewardData()
    local temp = {}
    temp[1] = FormatItem(self.vo.acCfg.finishReward,nil,true)
    temp[2] = FormatItem(self.vo.acCfg.showR1,nil,true)
    temp[3] = FormatItem(self.vo.acCfg.showR2,nil,true)
    return temp
end

--是否是第一次领奖
function acFshhVoApi:isFristCharge()
   local able = true
   if self.vo and self.vo.n and self.vo.n > 0 then
        able = false
   end
   return able
end


function acFshhVoApi:getChargeRewardData()
    local temp = {}
    local chargeReward = acFshhVoApi:getAcCfg("chargeReward")
    local firstChargeReward = acFshhVoApi:getAcCfg("firstChargeReward")
    if self:isFristCharge() then
        return firstChargeReward
    else
        return chargeReward 
    end
end

--是否可以领取充值奖励
function acFshhVoApi:isGetChargeReward()
    local num = 0
    local able = false
    local chargeGem = self:getAcCfg("chargeGem")
    if self.vo and self.vo.c then
        local n = self.vo.n or 0
        num = (self.vo.c - (n * chargeGem)) / chargeGem
        if math.floor(num) > 0 then
            able = true
        end
    end
    return able
 end

 --1未完成 2 可领取 3 已经领取
function acFshhVoApi:getBoxState(idx,attackNum)
    local taskList = acFshhVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    local score = cfg.value or 0

    if self:getBoxTaskState(idx) then
        return 3
    end
    local condition = false 
    if self.vo.tk then
        local fshh1 = self.vo.tk["fshh1"]
        if fshh1 then
            local num  = fshh1["t" ..cfg.shipType]
            if num and num >= cfg.condition then
                condition = true
            end
        end
    end
    if attackNum >= score and condition then
        return 2
    end

    return 1
end

function acFshhVoApi:getSelfKillNum(idx)
    local tempNum = 0
    local maxNum = 0
    local taskList = acFshhVoApi:getAcCfg("taskList")
    local tfg = taskList[2]
    local cfg = tfg and tfg[idx]
    maxNum = cfg.condition or 0
    if self.vo.tk then
        local fshh1 = self.vo.tk["fshh1"]
        if fshh1 and cfg then
            local num  = fshh1["t" ..cfg.shipType]
            if num then
                tempNum = num > maxNum and maxNum or num
            end
        end
    end
    return tempNum,maxNum
end

-- 排行榜数据
function acFshhVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			-- if sData.data then
			-- 	self:updateData(sData.data)
			-- end

			if sData.data.rlist and callback then
				callback(sData.data.rlist)
			end
		end
	end
	socketHelper:fshh_getrank(realSwitchSubTab)
end
 

function acFshhVoApi:showResultDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFshhResultDialog"
    local td = acFshhResultDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        noTouch = false,
        isUseAmi = true,
        ship = params.ship,
        closeUseAmi = true,
        bkg = "BlackBg.png",
        dataTb = params.dataTb,
        closeCallBack = params.closeCallBack,
    }
    td:init(initData)
end

--是否是第一次领奖
function acFshhVoApi:getShipCfg()
    local temp = {}
    if self.vo and SizeOfTable(self.vo.ship) > 0 then
        local group = self:getAcCfg("group")
        -- local shipG = group[self.vo.gid]
        local shipList = self:getAcCfg("shipList")
        for key, value in pairs(self.vo.ship) do
            table.insert(temp,shipList[value[4]])
        end
    end
    return temp
 end

--获得船的状态 1 正常 2着火破损 3死亡
function acFshhVoApi:getShipState(id)
     -- [
        --     2,  -- 贴纸位置
        --     100,  -- 剩余血量
        --     0  -- 已观察次数
        -- ],
    local state = 1
    if SizeOfTable(self.vo.ship) == 0 then 
        return 3
    end
    local cfg = self:getShipCfg()
    local shipCfgHp = cfg[id].hp
    local shipHp = self.vo.ship[id][2]
    if shipHp <= 0 then
        state = 3
    elseif shipHp < shipCfgHp then
        state = 2
    elseif shipHp == shipCfgHp then
        state = 1
    end
    return state
end

function acFshhVoApi:attack(shipid,atp,callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acFshhVoApi:updateData(sData.data.fshh)
            if sData.data.fshh.reward then
                FormatItem2(sData.data.fshh.reward, true, true)
            end
           if callBack then
                callBack()
           end
           if sData.data.fshh.kill then 
                self:syncData(205,{kill = sData.data.fshh.kill})
           end
        else
            if canBack then
                canBack()
           end
        end
    end
    socketHelper:fshh_attack(shipid,atp,attackFunc)
end

function acFshhVoApi:buyFind(callBack,canBack)
    local function attackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fshh then
            acFshhVoApi:updateData(sData.data.fshh)
           if callBack then
                callBack()
           end
        else
            if canBack then
                canBack()
           end
        end
    end
    socketHelper:fshh_buyfind(attackFunc)
end

function acFshhVoApi:getFindCostNum()
   local costNum = 0
   local addCost = self:getAcCfg("addCost")
   if self.vo and self.vo.a7 and self.vo.a7 > 0 then
        costNum = 0
   else
        local fc = self.vo.fc + 1
        local size = SizeOfTable(addCost)
        local max = fc > size and size or fc
        costNum = addCost[max]
   end
   return costNum
end

function acFshhVoApi:getAttackProList()
    local attackProps = acFshhVoApi:getAcCfg("attackProps")
    local attackList = FormatItem(attackProps,nil,true)
    
    for key, value in pairs(attackList) do
        if self.vo[value.key] then
            value.num = self.vo[value.key]
        end
    end
    return attackList
end

function acFshhVoApi:getProNum(key)
    local num = 0 
    if self.vo[key] then
        num = self.vo[key]
    end
    return num
end

function acFshhVoApi:isOver()
    local able = false
    local list = self:getAttackProList()
    local p1,p2 = list[1].key,list[2].key
    if self.vo[p1] == 0 and self.vo[p2] == 0 then
        able = true
    end
    return able
end

function acFshhVoApi:getShipData()
    local ship = self.vo.ship
    local isOver = self:isOver()
    if isOver then
        return {}
    end
    return ship
end


function acFshhVoApi:getTaskRedByKey(tkey)
    local able = false
    -- local cfg = self.vo.acCfg.taskList[tkey]
    -- for key, value in pairs(cfg) do
    --     local state = self:getTaskState(tkey,value.index)
    --     if state == 2 then
    --         able = true
    --     end
    -- end
    return able
end

function acFshhVoApi:getTaskRedPoint()
    local able = false
    if self.vo then
        for k,v in pairs(self.vo.acCfg.taskList[1]) do
            local state = self:checkTaskState(v.index)
            if state == 2 then
                able = true
            end
        end
    end   
    return able
end

function acFshhVoApi:boxCanReward()
    local able = false
    if self.vo then
        local attackNum = self.vo.kill or 0
        for k,v in pairs(self.vo.acCfg.taskList[2]) do
            local state = self:getBoxState(v.index,attackNum)
            if state == 2 then
                able = true
            end
        end
    end   
    return able
end

-- 前端发送同步消息 205
function acFshhVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params = {}
    if sType==205 then -- 全服击杀进度
        params.kill = paramTb.kill
    end
    chatVoApi:sendUpdateMessage(sType,params)
end

-- 前端收取同步消息 205
function acFshhVoApi:reciveData(sType,params)
    if sType==205 then -- 建筑燃烧
        if params.kill then
            self:updateData(params)
            eventDispatcher:dispatchEvent("fshh.kill.refresh",params)
        end
    end 
end

--是否完美击杀
function acFshhVoApi:getEndReward()
    local temp = {}
    local temp1 = {}
    local temp_wm = {}
    local temp1_wm = {}
    if self.vo.rw and SizeOfTable(self.vo.rw[2]) > 0 then
        local data = self.vo.rw[2]
        for k, v in pairs(data) do
            if v[1] then
                table.insert(temp,v[1])
                -- for key, value in pairs(v[1]) do
                    
                -- end
            end
            if v[2] then
                table.insert(temp_wm,v[2])
                -- for key, value in pairs(v[2]) do
                --     table.insert(temp_wm,value)
                -- end
            end
        end
    end

    local insert = function(t1,t2)
        for key, value in pairs(t1) do
            local rd = FormatItem(value,nil,true)
            for i,iv in pairs(rd) do
                table.insert(t2,iv)
            end
        end
    end
    insert(temp,temp1)
    insert(temp_wm,temp1_wm)
    return temp1,temp1_wm
end

function acFshhVoApi:getTextVer()
    local ver = 1
    local textVer = self:getAcCfg("textVer")
    if textVer then
        ver = textVer
    end
    return ver
end

-- 是否是领奖时间
function acFshhVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acFshhVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end
