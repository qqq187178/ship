acHwlkVoApi = {}

function acHwlkVoApi:getAcVo()
    return activityVoApi:getActivityVo("hwlk")
end

function acHwlkVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateSpecialData(data)
    activityVoApi:updateShowState(vo)
end

function acHwlkVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acHwlkVoApi:isToday()
    local isToday=false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end

function acHwlkVoApi:getDailyGiftLeftNum()
    local vo = acHwlkVoApi:getAcVo()
    local cfg = vo.acCfg
    local buyLimit = cfg.buyLimit
    -- local onePrice = cfg.buyCost
    -- local maxNum
    -- local proNum = playerVoApi:getGems()
    -- local canNum = math.floor(proNum / onePrice)

    -- if vo.b>=buyLimit then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hwlk_tab1_limit_tips"),30)
    --     return
    -- end

    -- local function gotoPayHandler()
    --     G_goToDialog("gb", self.layerNum + 1, true)
    -- end
    
    -- if canNum == 0 then 
    --     smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    --     return 
    -- end
    return buyLimit-vo.b, buyLimit
end

function acHwlkVoApi:getDailyGiftProp()
    return FormatItem(self:getAcVo().acCfg.drawProp,nil,true)[1]
end

function acHwlkVoApi:getDailyGiftCostGems()
    return self:getAcVo().acCfg.buyCost
end

function acHwlkVoApi:requestDailyGiftBuy(callBack,num)
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.hwlk then
                acHwlkVoApi:updateData(sData.data.hwlk)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb23"),30)
                if callBack then
                    callBack()
                end
            end
        end
    end

    socketHelper:hwlk_buy(num, getRawardCallback)
end

--是否有可领奖的
function acHwlkVoApi:canReward() 
    return self:canReward_tab1() or self:canReward_tab2()
end

function acHwlkVoApi:canReward_tab1()
    local canReward = false
    for i=1,5 do
        if self:getCellRewrdState(i,5)==true then
            return true
        end
        if self:getCellRewrdState(5,i)==true then
            return true
        end
    end
    return false
end

function acHwlkVoApi:canReward_tab2() 
    return false
end

function acHwlkVoApi:getBigRewardIdx(lie, hang)
    local idx = 0
    if hang==1 and lie==5 then
        idx=1
    elseif hang==2 and lie==5 then
        idx=2
    elseif hang==3 and lie==5 then
        idx=3
    elseif hang==4 and lie==5 then
        idx=4
    elseif hang==5 and lie==1 then
        idx=5
    elseif hang==5 and lie==2 then
        idx=6
    elseif hang==5 and lie==3 then
        idx=7
    elseif hang==5 and lie==4 then
        idx=8
    elseif hang==5 and lie==5 then
        idx=9
    end
    return idx
end

function acHwlkVoApi:getCellRewrdState(lie, hang)
    local vo = acHwlkVoApi:getAcVo(0)
    local canDraw = true
    if vo.gz==nil then
        return 2 --不能领取，未领取
    end

    for k,v in pairs(vo.aw or {}) do
        local idx = self:getBigRewardIdx(lie, hang)
        if v==idx then
            return 0 --已领取
        end
    end

    if hang==5 and lie~=5 then
        for i=1,4 do
            for j=1,4 do
                if j==lie and vo.gz[i][j]==0 then
                    canDraw=false
                end
            end
        end
    elseif lie==5 and hang~=5 then
        if vo.gz[hang][1]==0 or vo.gz[hang][2]==0 or vo.gz[hang][3]==0 or vo.gz[hang][4]==0 then
            canDraw=false
        end
    elseif lie==5 and hang==5 then
        for i=1,4 do
            for j=1,4 do
                if vo.gz[i][j]==0 then
                    canDraw=false
                end
            end
        end
    end
    if canDraw==true then
        return 1 --可领取
    end
    return 2
end