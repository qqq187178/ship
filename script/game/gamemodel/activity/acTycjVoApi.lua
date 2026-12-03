-- 活动 汤圆抽奖
acTycjVoApi = {
    vo = nil,
}

function acTycjVoApi:clearAll()
    self.vo = nil
end

function acTycjVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("tycj")
    end
    return self.vo
end

function acTycjVoApi:getAcVo()
    return self:getVo()
end

function acTycjVoApi:getCfg(key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function acTycjVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acTycjVoApi:canReward()
    local vo = self:getVo()
    if (not vo) or (not vo.acCfg) then
        return false
    end
    return self:checkTaskCanReward()
end

function acTycjVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acTycjVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acTycjVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 是否是领奖时间
function acTycjVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acTycjVoApi:requestInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.tycj)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acTycj_get(requestCallBack)
end

function acTycjVoApi:requestChoose(callBack,choose)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.tycj)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acTycj_choose(requestCallBack,choose)
end

function acTycjVoApi:requestLottery(callBack,lotteryType,layerNum)
    local vo = self:getVo()
    if self:checkCanLottery() == false then
        local tipStr = getlocal("acTycj_lotteryPrompt3")
        if vo and vo.appear >= 2 then
            tipStr = getlocal("acTycj_v"..vo.appear.."_lotteryPrompt3")
        end
        G_showTipsDialog(tipStr, 28)
        do return end
    end
    local drawP = self:getLotteryProp()

    local costNum = self:getLotteryCostNum(lotteryType)
    if costNum > self:getLotteryPropNum() then
        G_showTipsDialog(getlocal("acTycj_lotteryPrompt2", {drawP.name}), 28)
        do return end
    end

    local lotteryTypeStr = getlocal("acTycj_lotteryBtn"..lotteryType)

    if vo and vo.appear >= 2 then
        lotteryTypeStr = getlocal("acTycj_v2_lotteryBtn"..lotteryType)
    end

    local function confirm()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                -- 抽中的目标类型 targetType: 1=饼干 2=汤圆
                local targetType = sData.data.tycj.rewardtype
                local targetId = sData.data.tycj.rewardId or self:getLastLotteryTargetId(targetType)
                local oldStatusList = self:getLotteryStatusList(targetType, true)
                local oldStatusList1 = targetType == 2 and self:getLotteryStatusList(1, true) or nil
                self:updateSpecialData(sData.data.tycj)
                if callBack then
                    callBack(targetId,targetType,sData.data.tycj.reward,oldStatusList,oldStatusList1)
                end

                G_dadian2("acTycj_lotteryTimes"..lotteryType, 1)
            end
        end
        socketHelper:acTycj_lottery(requestCallBack,lotteryType,costNum)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("acTycj_lotteryPrompt1",{costNum,drawP.name,lotteryTypeStr}),nil,layerNum)
end

function acTycjVoApi:requestTaskReward(callBack,idx,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.tycj)
            if sData.data.tycj.reward then
                FormatItem2(sData.data.tycj.reward,true,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acTycj_taskReward(requestCallBack,idx,num)
end

function acTycjVoApi:requestShopBuy(callBack,idx,num,cost,use)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.tycj)
            if sData.data.tycj.reward then
                FormatItem2(sData.data.tycj.reward,true,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acTycj_shopBuy(requestCallBack,idx,num,cost,use)
end

function acTycjVoApi:showSelectRewardSD(layerNum,tyId,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTycjSelectRewardSD"
    local td = acTycjSelectRewardSD:new()
    local titleStr = getlocal("acTycj_selectRwdTitle")
    local vo = self:getVo()
    if vo and vo.appear >= 2 then
        titleStr = getlocal("acTycj_v2_selectRwdTitle")
    end
    local params = {width = 540, height = 540, layerNum = layerNum, titleStr = titleStr, tycjSelectKey=self:getTyKey(tyId), tycjSelectCallBack=callBack}
    td:init(params)
end

function acTycjVoApi:getLotteryProp()
    return FormatItem(self:getCfg("drawProp"), nil, true)[1]
end

function acTycjVoApi:getLotteryPropNum()
    local num = 0
    local vo = self:getVo()
    if vo and vo.prop1 then
        num = vo.prop1
    end
    return num
end

-- 已经抽了几次奖
function acTycjVoApi:getLotteryHasNum(lotteryType)
    return self:getTargetEatNum(lotteryType)
end

-- 获取抽奖所需的道具数量   lotteryType：1=拆礼物 2=吃汤圆
function acTycjVoApi:getLotteryCostNum(lotteryType)
    local bRet = 0
    local num = self:getLotteryHasNum(2)
    local cfg = self:getCfg("cost"..lotteryType)
    bRet = cfg[num+1] or cfg[#cfg]
    return bRet
end

function acTycjVoApi:getTaskSchedule(taskIdx)
    local cur = 0
    if self:getVo() and self:getVo().task and self:getVo().task[taskIdx] then
        cur = self:getVo().task[taskIdx][1] or 0
    end
    local total = self:getCfg("taskList")[taskIdx]["value"]
    return cur, total
end

function acTycjVoApi:getTaskCompleteNum(taskIdx)
    local cur = 0
    if self:getVo() and self:getVo().task and self:getVo().task[taskIdx] then
        cur = self:getVo().task[taskIdx][2] or 0
    end
    local total = self:getCfg("taskList")[taskIdx]["times"]
    return cur, total
end

function acTycjVoApi:getShopLeftNum(index)
    local bRet = self:getCfg("shopList")[index].buyLimit
    if self:getVo() and bRet and self:getVo().shopBuyNum and self:getVo().shopBuyNum[index] then
        bRet = bRet - self:getVo().shopBuyNum[index]
    end
    return bRet
end


function acTycjVoApi:getSelectRewardCfg(key)
    local cfg = self:getCfg(key)
    return FormatItem(cfg, nil, true)
end

-- 获取汤圆类型 1=自选汤圆 2=普通汤圆
function acTycjVoApi:getTangYuanType(tyId)
    if tyId <= self:getCfg("tyNums2") then
        return 1
    else
        return 2
    end
end

-- 汤圆状态 1=未吃 2=已吃
function acTycjVoApi:getTangYuanStatus(tyId)
    local bRet = 1
    if self:getVo() and self:getVo().tyStatus then
        for k, v in pairs(self:getVo().tyStatus) do
            if G_checkIsSameNumber(tyId, v) then
                bRet = 2
                do break end
            end
        end
    end
    return bRet
end

function acTycjVoApi:getTyKey(tyId)
    return "r"..tyId
end

function acTycjVoApi:getTyPicId(tyId)
    local tyType = self:getTangYuanType(tyId)
    if tyId == 1 then
        tyType = 1
    else
        tyType = tyType + 1
    end
    return tyType
end

function acTycjVoApi:getTangYuanPic(tyId)
    local tyStatus = self:getTangYuanStatus(tyId)
    local tyPicId = self:getTyPicId(tyId)
    local vo = self:getVo()
    if vo and vo.appear >= 2 then
        return "acTycj_v"..vo.appear.."_ty"..tyPicId.."_"..tyStatus..".png"
    else
        return "acTycj_ty"..tyPicId.."_"..tyStatus..".png"
    end
end

function acTycjVoApi:getTangYuanBg(tyId)
    local tyStatus = self:getTangYuanStatus(tyId)
    local tyPicId = self:getTyPicId(tyId)
    local vo = self:getVo()
    if vo and vo.appear == 2 then
        return "acTycj_v"..vo.appear.."_tyRwdBg"..tyStatus..".png"
    else
        return "acTycj_ty"..tyPicId.."RwdBg"..tyStatus..".png"
    end
end

function acTycjVoApi:getTyRewardSelect(key)
    local bRet = {}
    if self:getVo() and self:getVo().chooseRwd then
        bRet = self:getVo().chooseRwd
    end
    if key then
        return bRet[key]
    end
    return bRet
end

function acTycjVoApi:getSelectRewardByTyId(tyId)
    local rwdIdx = self:getTyRewardSelect(self:getTyKey(tyId))
    local cfg = self:getSelectRewardCfg(self:getTyKey(tyId))
    return cfg[rwdIdx]
end

function acTycjVoApi:getTyNormalRewardByTyId(tyId)
    local list = FormatItem(self:getCfg("pool"),nil,true)
    return list[tyId]
end

function acTycjVoApi:checkSelectRewardFlag(key,rwdIdx)
    return G_checkIsSameNumber(self:getTyRewardSelect(key), rwdIdx) 
end

function acTycjVoApi:getRbRewardByRbId(rbId)
    local list = FormatItem(self:getCfg("pool"),nil,true)
    return list[tyId]
end

function acTycjVoApi:getTaskStatus(taskIdx)
    local cfg = self:getCfg("taskList")[taskIdx]
    local getTimes, maxTimes = self:getTaskCompleteNum(taskIdx)
    local cur, total = self:getTaskSchedule(taskIdx)
    local bRet = 1
    if cfg.type == "dl2" then
        bRet = 3
    end
    if cur >= total or cfg.type == "hf" then
        bRet = 2
    end
    if maxTimes > 0 and getTimes >= maxTimes then
        bRet = 3
    end
    return bRet
end

function acTycjVoApi:getShopProp()
    return FormatItem(self:getCfg("shopProp"), nil, true)[1]
end

function acTycjVoApi:getShopPropNum()
    local num = 0
    local vo = self:getVo()
    if vo and vo.prop2 then
        num = vo.prop2
    end
    return num
end

function acTycjVoApi:getViewId()
    local viewId = 3
    if G_SH <= 960 then
        viewId = 1
    elseif G_SH <= 1136 then
        viewId = 2
    end
    return viewId
end

function acTycjVoApi:getTyPos(tyId)
    local viewId = self:getViewId()
    local vo = self:getVo()
    if vo and vo.appear == 2 then
        viewId = 1
    end
    local pos = self:getCfg("tyPos"..viewId)[tyId]
    local bRet = ccp(pos[1], pos[2])
    if vo and vo.appear == 2 then
        bRet = ccp(pos[1], G_SH - pos[2])
    end
    return bRet
end

function acTycjVoApi:getRbPos(rbId)
    local viewId = self:getViewId()
    local vo = self:getVo()
    if vo and vo.appear == 2 then
        viewId = 1
    end
    local pos = self:getCfg("hbPos"..viewId)[rbId]
    local bRet = ccp(pos[1], pos[2])
    if vo and vo.appear == 2 then
        bRet = ccp(pos[1], G_SH - pos[2])
    end
    return bRet
end

-- 饼干状态 1=未吃 2=已吃
function acTycjVoApi:getRedBagStatus(rbId)
    local bRet = 1
    if self:getVo() and self:getVo().rbStatus then
        for k, v in pairs(self:getVo().rbStatus) do
            if G_checkIsSameNumber(rbId, v) then
                bRet = 2
                do break end
            end
        end
    end
    return bRet
end

function acTycjVoApi:getLotteryStatusList(lotteryType,format)
    local list = {}
    if self:getVo() then
        if lotteryType == 1 and self:getVo().rbStatus then
            list = self:getVo().rbStatus
        elseif lotteryType == 2 and self:getVo().tyStatus then
            list = self:getVo().tyStatus
        end
    end
    if list and format == true then
        local tmp = {}
        for k,v in pairs(list) do
            tmp[v] = 1
        end
        list = tmp
    end
    return list
end

-- 获取此次抽奖所中目标的id
function acTycjVoApi:getLastLotteryTargetId(lotteryType)
    local list = self:getLotteryStatusList(lotteryType)
    if list then
        return list[#list]
    end
end

function acTycjVoApi:getTargetEatNum(lotteryType)
    local list = self:getLotteryStatusList(lotteryType)
    return (list == nil and 0 or #list)
end

function acTycjVoApi:checkCanLottery()
    local tb = self:getTyRewardSelect()
    if SizeOfTable(tb) >= 4 then
        return true
    else
        return false
    end
end

function acTycjVoApi:getTaskList()
    local bRet = G_clone(self:getCfg("taskList"))
    local function sortFunc(a, b)
        if a and b then
            local aStatus = self:getTaskStatus(a.index) % 3
            local bStatus = self:getTaskStatus(b.index) % 3
            if aStatus == bStatus then
                return a.index < b.index
            else
                return aStatus > bStatus
            end
        end
        return false
    end
    table.sort(bRet, sortFunc)
    return bRet
end

function acTycjVoApi:getRbItem()
    local cfg = {tycj={{p3=1,index=1}}}
    return FormatItem(cfg, nil, true)[1]
end

function acTycjVoApi:checkTaskCanReward()
    local cfg = self:getCfg("taskList")
    for k,v in pairs(cfg) do
        if v.type ~= "hf" and self:getTaskStatus(v.index) == 2 then
            return true
        end
    end
    return false
end

-- 获取目前剩余未得到的奖励id 
function acTycjVoApi:getLeftTargetIdList(lotteryType, oldStatusList)
    local bRet = {}
    local len = lotteryType == 1 and (self:getCfg("hbNums")+1) or self:getCfg("tyNums")
    local hasList = oldStatusList or self:getLotteryStatusList(lotteryType, true)
    for k = 1, len, 1 do
        if hasList[k] ~= 1 then
            table.insert(bRet, k)
        end
    end
    return bRet
end

-- 获取抽奖动画跳跃的目标id列表 
-- targetId：中奖id
function acTycjVoApi:getActionIdList(lotteryType, targetId, oldStatusList)
    local jumpTimes = math.random(4, 6)
    local leftIdList = self:getLeftTargetIdList(lotteryType, oldStatusList)
    local jumpIdTb = {targetId}
    -- print("getActionIdList == ",lotteryType, targetId, jumpTimes)
    -- G_dayin(leftIdList)
    if #leftIdList > 1 then
        -- 剩余的奖励数量足够不重复
        if #leftIdList > jumpTimes then
            for k = 1, jumpTimes, 1 do
                local idx = math.random(1, #leftIdList)
                -- 前面不重复，但是第一个不能与中奖id相同
                if k == 1 then
                    while (leftIdList[idx] == targetId) do
                        idx = math.random(1, #leftIdList)
                    end
                end
                table.insert(jumpIdTb, 1, leftIdList[idx])
                table.remove(leftIdList, idx)
            end
        else
            local tmp = {}
            if #leftIdList == 2 then
                local otherId = nil
                for k, v in pairs(leftIdList) do
                    if v ~= targetId then
                        otherId = v
                        do break end
                    end
                end
                local tmp2 = {otherId, targetId}
                -- print("otherId == ",otherId)
                for k = 1, jumpTimes, 1 do
                    table.insert(tmp, tmp2[2-k%2])
                end
                -- G_dayin(tmp)
            else
                for k = 1, jumpTimes, 1 do
                    local idx = math.random(1, #leftIdList)
                    -- 可重复选择，但是不能与上一个相同，并且第一个不能与中奖id相同
                    while ((k == 1 and leftIdList[idx] == targetId) or (k > 1 and tmp[k-1] == leftIdList[idx])) do
                        idx = math.random(1, #leftIdList)
                    end
                    table.insert(tmp, leftIdList[idx])
                end
            end
            for k, v in pairs(tmp) do
                table.insert(jumpIdTb, 1, tmp[k])
            end
        end
    end
    -- G_dayin(jumpIdTb)
    return jumpIdTb
end


