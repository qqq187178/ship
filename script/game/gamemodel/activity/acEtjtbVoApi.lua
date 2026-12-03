acEtjtbVoApi = {}

function acEtjtbVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("etjtb")
    return self.vo
end

function acEtjtbVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

--选择本层奖励
function acEtjtbVoApi:showChooseCurFloorRewardDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbCurFloorRewardDialog"
    local td = acEtjtbCurFloorRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_etjtb_curfloor_pop_title"),
        noTouch = true,
        closeCallBack = params.closeCallBack,
    }
    td:init(initData)
end

-- 活动主界面
function acEtjtbVoApi:showDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acEtjtbDialog"
    local acTitle = "activity_etjtb_title"
    local openDialog=acEtjtbDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

--道具获取途径的弹板
function acEtjtbVoApi:showEtjPropGetWaysSD(layerNum, titleStr, acType, wayTb,closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {closeCallBack = closeCallBack,layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, noTouch=true}}
	td:init(params)
end

function acEtjtbVoApi:canReward()
    local able = false
    local vo = self:getAcVo()
    if not vo then
        return false
    end
    local taskRed = self:getTaskRed()
    if taskRed then
        able = true
    end
    return able 
end

--任务状态 1未完成 2 已完成未领取 3已领取
function acEtjtbVoApi:getTaskState(tab,id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local cfg =  vo.acCfg.taskList[tab]
    if not cfg then
        return 1
    end
    local max = cfg[id].value
    local cur = vo.task[tab][id][1]
    local pro = vo.task[tab][id][2]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

function acEtjtbVoApi:getTaskRed()
    local able = false
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        for k1, v1 in pairs(value) do
            local state = self:getTaskState(key,v1.index)
            if state == 2 then
                able = true
            end
        end
    end
    return able
end

function acEtjtbVoApi:getTaskRedByKey(tkey)
    local able = false
    local cfg = self.vo.acCfg.taskList[tkey]
    for key, value in pairs(cfg) do
        local state = self:getTaskState(tkey,value.index)
        if state == 2 then
            able = true
        end
    end
    return able
end

function acEtjtbVoApi:getCfgByFloor()
    local cfg 
    for key, value in pairs(self.vo.acCfg.mapList) do
        local floor = value.floor
        if floor[1] <= self.vo.f and self.vo.f <= floor[2] then
            cfg = value
        end
    end
    return cfg
end

--是否选择过奖励
function acEtjtbVoApi:isChooseReward()
    local able = false
    if self.vo.cr[2] ~= 0 then
        able = true
    end
    return able
end

--抽奖获得的奖励ID
function acEtjtbVoApi:getRewardId()
    local size = SizeOfTable(self.vo.np)
    if size > 0 then
        return self.vo.np[1]
    else
        local cfg = self:getCfgByFloor()
        local rd = FormatItem(self.vo.acCfg[cfg.nextRPool], nil, true)
        for key, value in pairs(rd) do
            if value.type == "etjtb" then
                return key
            end
        end
    end
end

--获取当前格子数据
function acEtjtbVoApi:getCurGridData(row,col)
    if self.vo.m[row] and self.vo.m[row][col] then
        return self.vo.m[row][col]
    end
end

--检查行走道具数量
function acEtjtbVoApi:checkSearchProp()
    if self.vo.p1 > 0 then
        return true
    else
        return false
    end
end

--获得选择奖励数据
function acEtjtbVoApi:getSplitRewardData(index)
    local num = 1
    local idx = 1
    local temp = {}
    local data = self.vo.acCfg.showRewardList[index]
    if not data then
        return temp
    end
    local rd = FormatItem(data.r, nil, true)
    for key, value in pairs(rd) do
        if not temp[idx] then
            temp[idx] = {}
        end
        temp[idx][num] = value
        num = num + 1
        if num > 5 then
            num = 1
            idx = idx + 1
        end
    end
    return temp
end

--获取主界面奖励数据
function acEtjtbVoApi:getMainRewardData()
    local cfg = self:getCfgByFloor()
    local rd = FormatItem(cfg.showReward, nil, true)
    return rd
end

--获取奖励预览数据
function acEtjtbVoApi:getPreRewardData()
    local temp = {}
    local cfg = self:getCfgByFloor()
    local rN = self.vo.cr[1] or 1    -- self.acCfg[cfg.cellRPool[rN]],
    local arr= {
        self.vo.acCfg[cfg.cellRPool[rN]],
        self.vo.acCfg[cfg.boxRPool],
        self.vo.acCfg[cfg.monsterRPool], 
        self.vo.acCfg[cfg.nextRPool],
    }
    for i =1,#arr do
        local rd = FormatItem(arr[i], nil, true)
        temp[i] = rd
    end
    return temp
end

--获取抽奖道具数据
function acEtjtbVoApi:getDrawRewardData()
    local cfg = self:getCfgByFloor()
    local rd = FormatItem(self.vo.acCfg[cfg.nextRPool], nil, true)
    return rd
end

--传送门已开奖励数据
function acEtjtbVoApi:getNPData()
    local temp = {}
    local cfg = self:getCfgByFloor()
    local rd = FormatItem(self.vo.acCfg[cfg.nextRPool], nil, true)
    for key, value in pairs(self.vo.np) do
        temp[#temp + 1] = rd[value]
    end
    return temp
end

--获得任务数据
function acEtjtbVoApi:getTaskData(tab)
    local temp = {}
    local data = G_clone(self.vo.acCfg.taskList[tab])
    for key, value in pairs(data) do
        temp[value.index] = value
        local state = self:getTaskState(tab,value.index)
        if state == 1 then
            temp[value.index].sort = 200
        elseif state == 2 then
            temp[value.index].sort = 300
        elseif state == 3 then
            temp[value.index].sort = 100
        end
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.index < t2.index
        end
    end)
    return temp
end

--获取探照灯奖励
function acEtjtbVoApi:getPreTzdRewardData()
    local temp = {}
    local num = 1
    local idx = 1
    local cfg = self:getCfgByFloor()
    local rd = FormatItem(self.vo.acCfg[cfg.p2Pool], nil, true)
    for key, value in pairs(rd) do
        if not temp[idx] then
            temp[idx] = {}
        end
        temp[idx][num] = value
        num = num + 1
        if num > 4 then
            num = 1
            idx = idx + 1
        end
    end
    return temp
end

--是否可以一键探索
function acEtjtbVoApi:isAutoTs()
    local able = false
    for key, value in pairs(self.vo.m) do
        for k1, v1 in pairs(value) do
            if v1[2] == 0 then       --未走过
                able = true
            end
        end
    end
    return able
end

--获取探照灯配置
function acEtjtbVoApi:getTzdCfgById(id)
    local tzdCfgArr = {
        [1] =  {
            {1,0},
            {0,-1},
            {-1,0},
        },
        [2] =  {
            {1,0},
            {0,1},
            {-1,0},
        },
        [3] =  {
            {1,0},
            {0,-1},
            {-1,0},
            {0,1},
        },
        [4] =  {
            {1,-1},
            {0,-1},
            {-1,-1},
            {1,1},
            {0,1},
            {-1,1},
        },
        [5] =  {
            {2,0},
            {1,0},
            {-2,0},
            {-1,0},
            {0,1},
            {0,2},
            {0,-1},
            {0,-2},
        },
        [6] =  {
            {1,-1},
            {1,0},
            {1,1},
            {0,-1},
            {0,1},
            {-1,-1},
            {-1,0},
            {-1,1},
        },
        [7] =  {
            {1,-1},
            {1,0},
            {1,1},
            {0,-1},
            {0,1},
            {-1,-1},
            {-1,0},
            {-1,1},
            {2,0},
            {-2,0},
            {0,-2},
            {0,2},
        },
    }
    local cfg = tzdCfgArr[id]
    return cfg
end

function acEtjtbVoApi:getTzdIdxInkey(tzdkey)
    local idx = 1
    local cfg = self:getCfgByFloor()
    local rd = FormatItem(self.vo.acCfg[cfg.p2Pool], nil, true)
    for k, value in pairs(rd) do
        if value.key == tzdkey then
            idx = k
        end
    end
    return idx
end

--获得已经领取的探照灯的数量
function acEtjtbVoApi:getReceivedTzdNum()
    local num = 0
    for key, value in pairs(self.vo.m) do
        for k1, v1 in pairs(value) do
            if v1[1] == 6 and v1[4] == 1 then       --已经领取
                num = num + 1
            end
        end
    end
    return num
end

function acEtjtbVoApi:getDailyGiftLeftNum()
    local hasBuy = self.vo.bnum or 0
    local maxNum = self.vo.acCfg.buyDailyLimit
    return (maxNum-hasBuy), maxNum
end

function acEtjtbVoApi:getDailyGiftProp()
    return FormatItem(self.vo.acCfg.buyProp,nil,true)[1]
end

function acEtjtbVoApi:getDailyGiftCostGems()
    return self.vo.acCfg.buyCost
end

function acEtjtbVoApi:requestDailyGiftBuy(callBack,num)
    local function etjtbBuyCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.etjtb then
            self:updateData(sData.data.etjtb)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:etjtb_buy(etjtbBuyCallBack,num)
end

--获取一键探索需要多少道具
function acEtjtbVoApi:getAutoPropNums()
    local num = 0
    for key, value in pairs(self.vo.m) do
        for k1, v1 in pairs(value) do
            if v1[2] == 0 then       
                num = num + 1
            end
        end
    end
    return num
end















