acQdjmVoApi = {
    rankNum = -1,
}

function acQdjmVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("qdjm")
    return self.vo
end

function acQdjmVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acQdjmVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acQdjmVoApi:main(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.qdjm then
            -- self:updateData(sData.data.qdjm) 
            require "luascript/script/game/scene/gamedialog/activityAndNote/qdjm/acQdjmDialog"
            local openDialog=acQdjmDialog:new()
            local acTitle =  getlocal('activity_qdjm_title_v' .. vo.appear)
            local tabTb = {getlocal("ac_qdjm_tab1_v" .. vo.appear),getlocal("ac_qdjm_tab2_v" .. vo.appear)}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum,nil,nil,1);
            sceneGame:addChild(vd,layerNum + 1)
    --     end
    -- end
    -- socketHelper:mmpy_get(realSwitchSubTab)
end

function acQdjmVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.b and vo.b[1] then
		isToday=G_isToday(vo.b[1])
	end
	return isToday
end

function acQdjmVoApi:getSortData()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        local tempData = G_clone(value)
        tempData.sortIndex = value.i or value.index or key
        local state = self:checkTaskState(key)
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

function acQdjmVoApi:getAcCfg(key)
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

-- 获取外观版本
function acQdjmVoApi:getAppear()
    local appearValue = 1
    local vo = self:getAcVo()
    if vo and vo.appear then
        appearValue = vo.appear
    end
    return appearValue
end

--任务状态 1未完成 2 已完成未领取第一次  3已完成未继续领取 4 已领取
function acQdjmVoApi:checkTaskState(id)
    --    "task":[  -- 任务
    --             [
    --                 1,  -- 完成进度
    --                 1  -- 领取状态（1 已领取单倍，2 双倍）
    --             ],
    --         ]
    local vo = self:getAcVo()
    if not vo then
        return 1
    end

    local task = vo.task
    local cfg = vo.acCfg.taskList[id]

    -- 检查配置是否存在
    if not cfg then
        return 1
    end

    -- 检查任务数据是否存在
    if not task or not task[id] then
        return 1
    end

    -- 获取任务进度和领取状态
    local progress = task[id][1] or 0  -- 完成进度
    local receiveState = task[id][2] or 0  -- 领取状态（0=未领取，1=已领取单倍，2=已领取双倍）
    local needValue = cfg.v1 or 0  -- 任务要求值

    -- 状态 4：已领取双倍奖励
    if receiveState == 2 then
        return 4
    end

    -- 状态 4：已领取单倍奖励但没有直购（无法继续领取）
    if receiveState == 1 and (not vo.zg or vo.zg == 0) then
        return 4
    end

    -- 状态 3：已完成未继续领取（已领取单倍，且已购买直购，可以继续领取双倍）
    -- 关键条件：必须有 zg 值（已购买直购）
    if receiveState == 1 and vo.zg and vo.zg > 0 then
        return 3
    end

    -- 检查任务是否完成
    if progress >= needValue then
        -- 状态 2：已完成未领取第一次
        return 2
    else
        -- 状态 1：未完成
        return 1
    end
end

-- 判断某个任务可以领奖的状态 0 可领奖  1 未完成  2 已领取
-- 这个方法用于UI显示，将内部的4个状态映射为UI需要的3个状态
-- 返回值：status（状态），finishNum（完成进度），isContinue（是否是继续领取），needRecharge（是否需要充值）
function acQdjmVoApi:getTaskStatus(taskIndex)
    local vo = self:getAcVo()
    local status = 1  -- 默认未完成
    local finishNum = 0  -- 任务进度
    local isContinue = false  -- 是否是继续领取（第二次领取）
    local needRecharge = false  -- 是否需要充值才能继续领取

    if not vo or not vo.task or not vo.task[taskIndex] then
        return status, finishNum, isContinue, needRecharge
    end

    local taskSInfo = vo.task[taskIndex]
    local cfg = vo.acCfg.taskList[taskIndex]

    if taskSInfo and cfg then
        local needFinishNum = cfg.v1 or 0
        finishNum = taskSInfo[1] or 0
        local receiveState = taskSInfo[2] or 0  -- 0=未领取，1=已领取单倍，2=已领取双倍

        -- 已领取双倍奖励
        if receiveState == 2 then
            status = 2
        -- 已领取单倍奖励但没有直购（显示继续领取，点击后弹出充值弹窗）
        elseif receiveState == 1 and (not vo.zg or vo.zg == 0) then
            status = 0  -- 改为可领取状态
            isContinue = true  -- 标记为继续领取
            needRecharge = true  -- 标记需要充值
        -- 已领取单倍奖励且有直购（可以继续领取双倍）
        elseif receiveState == 1 and vo.zg and vo.zg > 0 then
            status = 0  -- 可领取
            isContinue = true  -- 标记为继续领取
            needRecharge = false  -- 已充值，不需要再充值
        -- 完成任务但未领取
        elseif receiveState == 0 and finishNum >= needFinishNum then
            status = 0  -- 可领取
        -- 未完成
        else
            status = 1
        end
    end

    return status, finishNum, isContinue, needRecharge
end


-- 获取任务数据（用于UI显示）
function acQdjmVoApi:getAcTaskInfo()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.taskList then
        return {}
    end

    local allTaskCfg = vo.acCfg.taskList
    local taskData = {}
    local hasR = false  -- 是否有可领取的奖励

    for k, v in pairs(allTaskCfg) do
        local taskIndex = k  -- 使用数组索引作为任务ID
        local tStatus, finishNum, isContinue, needRecharge = self:getTaskStatus(taskIndex)
        local sortIndex = tStatus * 1000 + taskIndex  -- 排序用的（可领取的排前面）

        table.insert(taskData, {
            tCfg = v,           -- 任务配置
            tIndex = taskIndex, -- 任务索引
            sortIndex = sortIndex,
            tStatus = tStatus,  -- 任务状态
            finishNum = finishNum,  -- 完成进度
            isContinue = isContinue,  -- 是否是继续领取
            needRecharge = needRecharge  -- 是否需要充值
        })

        if tStatus == 0 then
            hasR = true
        end
    end

    -- 排序：可领取的排在最前面，然后是未完成的，最后是已领取的
    local function sortFun(a, b)
        return a.sortIndex < b.sortIndex
    end
    table.sort(taskData, sortFun)

    return taskData, hasR
end


-- 领取任务奖励
-- taskIndex: 任务索引
-- callback: 回调函数
function acQdjmVoApi:getTaskReward(taskIndex, callback)
    local vo = self:getAcVo()
    if not vo then
        return
    end

    -- 检查任务状态
    local tStatus, finishNum = self:getTaskStatus(taskIndex)
    if tStatus ~= 0 then  -- 不是可领取状态
        return
    end

    -- 判断是领取单倍还是双倍奖励
    local taskSInfo = vo.task and vo.task[taskIndex]
    local receiveState = taskSInfo and taskSInfo[2] or 0
    local isDouble = 1  -- 0=领取单倍，1=领取双倍

    -- 如果已经领取过单倍且有直购，则领取双倍
    if receiveState == 1 and vo.zg and vo.zg > 0 then
        isDouble = 2
    end

    local function requestCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            -- 更新活动数据
            if sData.data and sData.data.qdjm then
                self:updateData(sData.data.qdjm)
            end

            -- 显示奖励
            if sData.data and sData.data.qdjm.reward then
                local reward = sData.data.qdjm.reward
                FormatItem2(reward, true, true)
            end

            if callback then
                callback()
            end
        end
    end
    socketHelper:qdjm_receive(isDouble, requestCallback)
end

function acQdjmVoApi:showResultDialog(params) 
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

function acQdjmVoApi:getProNum(key)
    local num = 0 
    if self.vo[key] then
        num = self.vo[key]
    end
    return num
end








function acQdjmVoApi:canReward()
    local canReward = false
	-- local vo = self:getAcVo()

	-- if activityVoApi:isStart(vo) == false then
	-- 	do return false end
	-- end

    -- canReward = self:checkTaskReward()

	-- if canReward == false then
	-- 	canReward = self:hasRankR()
	-- end

	return canReward
end

function acQdjmVoApi:checkTaskReward()
    local able = false
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.taskList then
        for key, value in pairs(vo.acCfg.taskList) do
            local state = self:checkTaskState(key)
            if state == 2 or state == 3 then
                able = true
                break
            end
        end
    end
    return able
end

function acQdjmVoApi:showGiftSD(layerNum,parent,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmZGSD"
    local td = acQdjmZGSD:new()
    local initData = {
        layerNum = layerNum + 1,
        width = G_SW,
        height = G_SH,
        titleStr = getlocal(""),
        -- noTouch = true,
        parent = parent,
        dataTb = {
             callback = callback
        }
    }
    td:init(initData)
end

function acQdjmVoApi:showSupplySD(layerNum,parent,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmSupplySD"
    local td = acQdjmSupplySD:new()
    local initData = {
        layerNum = layerNum + 1, 
        width = G_SW,
        height = G_SH,
        titleStr = getlocal(""),
        -- noTouch = true,
        parent = parent,
        dataTb = {
             callback = callback
        }
    }
    td:init(initData)
end

-- 显示购买道具弹窗
function acQdjmVoApi:showBuyPropSD(layerNum,closeCallBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/bzld/acBzldBuyPropSD"
    local td = acBzldBuyPropSD:new()
    local titleStr = getlocal("activity_czzj_tab2_new_price2")  -- "购买道具"
    local params = {
        layerNum = layerNum + 1,
        titleStr = titleStr,
        width = 571,
        height = 790,
        closeCallBack = closeCallBack
    }
    td:init(params)
end

function acQdjmVoApi:getAcIconSp(ver)
	local vo = self:getAcVo()
	local ver = vo and vo.appear or 1
   local picStr = "ac_qdjm_icon_v1.png"
    -- if ver > 1 then
    --     picStr = "ac_qdjm_icon_v"..ver..".png"
    -- end
	return CCSprite:createWithSpriteFrameName(picStr)
end

function acQdjmVoApi:getNextLevelProp()
    local upProp = self:getAcCfg("upProp")
    local num = self:getProNum(FormatItem(upProp)[1].key)
    local radarList = self:getAcCfg("radarList")
    local lvl = self.vo.lvl or 1
    local nlv = lvl > SizeOfTable(radarList) and SizeOfTable(radarList) or lvl
    local cfg = radarList[nlv]
    local pnum 
    if cfg.up then
        pnum = cfg.up - num
    end
    return pnum
end

function acQdjmVoApi:getRechargeState()
	local vo = self:getAcVo()
    if vo.zg and vo.zg > 0 then
        return true
    end
end

function acQdjmVoApi:getDoubleRewardList()
	local taskList = self:getAcCfg("taskList")
    -- local num = self.vo.zg - 1
	local tb = {}
    local keyTb = {}
	for k,v in pairs(taskList) do
        -- if k < num then
            if v.r then
                local item = FormatItem(v.r,nil,true)
                for k, v in pairs(item) do
                    if not keyTb[v.key .. "_" .. v.type] then
                        table.insert(tb,v)
                        keyTb[v.key .. "_" .. v.type] = v.key
                    else
                        -- keyTb[v.key] = keyTb[v.key] + v.num * 2
                    end
                end
            end
        -- end
	end
    -- for k,v in pairs(tb) do
    --     if keyTb[v.key] then
    --         v.num = keyTb[v.key]
    --     end
    -- end
	return tb
end

function acQdjmVoApi:buyGift(dw,callback)
    local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret and sData.data.qdjm then
			self:updateData(sData.data.qdjm)
            if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)	
			end
			if callback then
				callback(sData.data.qdjm)
			end
		end
    end	
    socketHelper:qd_zgbuy(socketCallback)
end


function acQdjmVoApi:isShowSupply()
    if self.vo and self.vo.zg and self.vo.zg - 1 > 0 then
        return true
    end
    return false
end

function acQdjmVoApi:isupply()
    if self.vo and self.vo.bl and self.vo.bl == 1 then
        return true
    end
    return false
end

function acQdjmVoApi:getSupplyRewardList()
	local taskList = self:getAcCfg("taskList")
    local dnum = self.vo.zg - 1
	local tb = {}
    local keyTb = {}
	for k,v in pairs(taskList) do
        -- if k < num then
        if v.r then
            local item = FormatItem(v.r,nil,true)
            for k, v in pairs(item) do
                if not keyTb[v.key .. "_" .. v.type] then
                    keyTb[v.key .. "_" .. v.type] = v.num
                    table.insert(tb,v)
                else
                    keyTb[v.key .. "_" .. v.type] = keyTb[v.key .. "_" .. v.type] + v.num
                end
            end
		end
        -- end
	end
    for k,v in pairs(tb) do
        if keyTb[v.key .. "_" .. v.type] then
            v.num = keyTb[v.key .. "_" .. v.type] * dnum
        end
    end
	return tb
end

-- 获取购买道具列表数据
-- 返回值：buyList（购买列表数据）
function acQdjmVoApi:getBuylist()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.radarList then
        return {}
    end

    local radarList = vo.acCfg.radarList  -- 商品配置列表
    local br = vo.br or {}  -- 已购买次数记录（数组，索引对应等级）
    local currentLvl = vo.lvl or 1  -- 当前雷达等级
    local playerGems = playerVoApi:getGems()  -- 玩家当前金币
    local drawProp = vo.acCfg.drawProp  -- 抽奖消耗道具（奖励道具）

    local buyList = {}

    for index, cfg in ipairs(radarList) do
        local itemData = {}

        -- 基础配置信息
        itemData.index = index  -- 档位索引
        itemData.lv = cfg.lv  -- 解锁等级
        itemData.dp = cfg.dp  -- 对应抽奖奖池
        itemData.bl = cfg.bl  -- 限购次数
        itemData.bc = cfg.bc  -- 消耗金币数
        itemData.up = cfg.up  -- 升级消耗
        itemData.reward = drawProp  -- 奖励道具（抽奖道具）

        -- 已购买次数
        itemData.buyNum = br[index] or 0

        -- 剩余可购买次数
        itemData.leftNum = math.max(0, cfg.bl - itemData.buyNum)

        -- 判断状态
        -- 状态 1：可购买
        -- 状态 2：已售罄
        -- 状态 3：等级不足
        -- 状态 4：金币不足（实际上也是状态1，只是价格显示红色）

        if currentLvl < cfg.lv then
            -- 状态 3：等级不足
            itemData.state = 3
            itemData.btnStr = getlocal("c_bzld_buy_tips", {cfg.lv})  -- "雷达{1}级解锁"
            itemData.btnEnabled = false
            itemData.btnPic = "newUI_btn5.png"
        elseif itemData.buyNum >= cfg.bl then
            -- 状态 2：已售罄
            itemData.state = 2
            itemData.btnStr = getlocal("soldOut")  -- "已售罄"
            itemData.btnEnabled = false
            itemData.btnPic = "newUI_btn5.png"
        else
            -- 状态 1：可购买（包括金币不足的情况）
            itemData.state = 1
            itemData.btnStr = getlocal("buy")  -- "购买"
            itemData.btnEnabled = true
            itemData.btnPic = "newUI_btn4.png"

            -- 判断金币是否足够（用于价格文字颜色）
            if playerGems < cfg.bc then
                itemData.gemsEnough = false  -- 金币不足
            else
                itemData.gemsEnough = true  -- 金币充足
            end
        end

        table.insert(buyList, itemData)
    end

    return buyList
end

function acQdjmVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmLotteryLogSD"
        local td=acQdjmLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acQdjmVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:qdjm_getlog(requestCallBack)
end


-- 奖励预览弹板
function acQdjmVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmRewardSD"
    local td = acQdjmRewardSD:new()

    local rewardList = {}
    local titleTb = {}
    local arr = {1,2,3,4}
    for i=1,4 do
        local rd =  FormatItem(self.vo.acCfg["p"..arr[i]], true, true)
        table.insert(rewardList, rd)
        table.insert(titleTb, getlocal("ac_qdjm_reward",{getlocal("ac_qdjm_color_"..arr[i])}))
    end
	
    local initData = {
        layerNum = layerNum + 1,
		width = 550,
		height = 735,
        titleStr = getlocal("ac_ryml_tab1"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
        noFormatR = true,
    }
    td:init(initData)
end

-- flag  -- 0 不跳过 1 跳过
function acQdjmVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
    local cacheKey = "qdjm_jump" .. zoneId.."@"..uid
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acQdjmVoApi:getJumpFlag()
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
    local cacheKey = "qdjm_jump" .. zoneId.."@"..uid
    
    local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

function acQdjmVoApi:pressCrackBtn(btnIdx, callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret and sData.data and sData.data.qdjm then
            self:updateData(sData.data.qdjm)
            if callback then
                callback(sData.data.qdjm.reward)
            end
        end
    end	
    socketHelper:qdjm_resolve(btnIdx, socketCallback)
end

-- 显示雷达等级升级奖励弹窗
-- layerNum: 层级
-- level: 升级到的等级
function acQdjmVoApi:showUpRewardDialog(layerNum, level)
    require "luascript/script/game/scene/gamedialog/activityAndNote/bzld/acBzldUpRewardDialog"
    local td = acBzldUpRewardDialog:new()

    -- 获取指定等级的奖池奖励
    local rewardKey = "p" .. level
    local rewardData = self.vo.acCfg[rewardKey]

    if not rewardData then
        -- 如果没有对应等级的奖励，不显示弹窗
        return
    end

    local initData = {
        layerNum = layerNum + 1,
        titleStr = "", -- 升级成功
        noTouch = false,
        isUseAmi = true,
        width = G_SW,
		height = G_SH,
        closeUseAmi = true,
        -- bkg = "BlackBg.png",
        dataTb = {rewardData}, -- 只传入当前等级的奖励
        level = level, -- 传入等级信息
    }
    td:init(initData)
end

function acQdjmVoApi:takeProgReward(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.qdjm and sData.data.reward then
            self:updateData(sData.data.qdjm)
            FormatItem2(sData.data.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:qdjm_takepreward(realSwitchSubTab)
end


function acQdjmVoApi:showProgSD(layerNum,closeCallFunc)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmProgSD"
    local td = acQdjmProgSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_qdjm_lb1"), width = 540, height = 720, 
        dataTb = {
            callBack = closeCallFunc

        }
    }
    td:init(params)
end


