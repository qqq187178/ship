-- 活动 军旅兑换
acJldhVoApi = {
    vo = nil,
    tempSelectDorm = nil, -- 页签二临时选择的橙色家具（家具的唯一id）
}

function acJldhVoApi:clearAll()
    self.vo = nil
    self:setTempSelect()
end

function acJldhVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("jldh")
    end
    return self.vo
end

function acJldhVoApi:getAcVo()
    return self:getVo()
end

function acJldhVoApi:setTempSelect(dormId)
    self.tempSelectDorm = dormId
end


function acJldhVoApi:getTempSelect()
    local furnVo = dormitoryVoApi:getFurnVoById(self.tempSelectDorm)
    if furnVo then
        return furnVo
    else
        self:setTempSelect()
        return nil
    end
end

function acJldhVoApi:getCfg(key)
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

-- 使用某种橙色家具兑换时需要消耗的物品信息以及可以获得的家具信息
function acJldhVoApi:getExchangeInfo(useDormId)
    local exchangeList = self:getCfg("exchangeList")
    if exchangeList[useDormId] then
        local costP = self:getCfg("exchangeNeed")
        local cfgInfo = exchangeList[useDormId]
        local costNumTb = cfgInfo.needPNums
        local costInfo = FormatItem(costP, nil, true)
        for i = 1, #costInfo, 1 do
            costInfo[i].num = costNumTb[i]
        end

        local getDormProp = FormatItem(cfgInfo.getP)[1]

        local pCfg = {dmt={}}
        pCfg.dmt[useDormId] = cfgInfo.nums
        local costDormProp = FormatItem(pCfg)[1]

        return costInfo, getDormProp, costDormProp
    end
end

-- 剩余的兑换红色家具的次数
function acJldhVoApi:getLeftExchangeNum()
    local vo = self:getVo()
    local ln = 0
    local limit = self:getCfg("exchangeLimit")
    if vo and vo.c then
        ln = math.max(0, limit-vo.c)
    end
    return ln
end

function acJldhVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acJldhVoApi:canReward()
    local vo = self:getVo()
    if (not vo) or (not vo.acCfg) then
        return false
    end
    return false
end

function acJldhVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acJldhVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acJldhVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 是否是领奖时间
function acJldhVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acJldhVoApi:requestInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jldh)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acJldh_init(requestCallBack)
end

function acJldhVoApi:requestExchange(callBack,idx,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jldh)
            if sData.data.jldh.reward then
                FormatItem2(sData.data.jldh.reward,true,true)
            end
            G_showTipsDialog(getlocal("killRace_troop_buy_ok_title"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acJldh_exchange(requestCallBack,idx,num)
end

-- 第二个页签的兑换
function acJldhVoApi:requestExchange_tab2(callBack,dormKey,dormId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.jldh)
            if sData.data.jldh.reward then
                FormatItem2(sData.data.jldh.reward,true,true)
            end
            if sData.data.dormitory then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
            end
            G_showTipsDialog(getlocal("killRace_troop_buy_ok_title"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acJldh_exchange2(requestCallBack,dormKey,dormId)
end

function acJldhVoApi:showExchangeSD(layerNum,need,target,shopIdx,closeCallBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJldhExchangeSD"
    local td = acJldhExchangeSD:new()
    local params = {width = 540, height = 400, layerNum = layerNum, titleStr = getlocal("code_gift"), needProp=need, targetProp=target, shopIdx=shopIdx, operateCallBack=closeCallBack}
    td:init(params)
end

-- 军旅兑换选择家具弹板
function acJldhVoApi:showSelectFurnSD(layerNum, selectFurnID, selectCallBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJldhSelectSD"
    local td = acJldhSelectSD:new(selectCallBack, selectFurnID)
    local params = {width = 550, height = 725, layerNum = layerNum, titleStr = getlocal("dailyAnswer_tab1_btn"), noTouch=true}
    td:init(params)
end

function acJldhVoApi:getPropLeftTimes(idx)
    local vo = self:getAcVo()
    local num = 0
    if vo and vo.shop then
        num = vo.shop[idx] or 0
    end
    local cfg = self:getCfg("shopList")[idx]
    num = cfg.limit - num
    return num
end

function acJldhVoApi:getNeedPropOwnNum(needProp)
    local num = 0
    local function getNumCallBack(numTb)
        num = numTb[1]
    end
    G_getModuleNumByItemId({needProp},getNumCallBack,true)
    return num
end

