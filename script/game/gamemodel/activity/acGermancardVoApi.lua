acGermancardVoApi={

}

function acGermancardVoApi:getAcVo()
	return activityVoApi:getActivityVo("germancard")
end

function acGermancardVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acGermancardVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

-- function acGermancardVoApi:showDialog(layerNum)
-- 	local function realSwitchSubTab(fn,data)
--         local ret,sData=base:checkServerData(data)
--         if ret==true and sData.data.germancard then
--             acGermancardVoApi:updateData(sData.data.germancard)

--             local function showDg()
-- 				require "luascript/script/game/scene/gamedialog/activityAndNote/acGermancardDialog"
-- 				local td=acGermancardDialog:new()
-- 				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("germancard_title"),true,layerNum)
-- 				sceneGame:addChild(dialog,layerNum)
--             end
--             local vo=acGermancardVoApi:getAcVo()
-- 			if vo and vo:isOver()==true then
-- 				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage27002"),28)
-- 				activityAndNoteDialog:updateTv()
-- 			else
-- 				showDg()
-- 			end
--         end
--     end
-- 	socketHelper:germancard_refresh(realSwitchSubTab)
-- end

function acGermancardVoApi:canReward()
    if self:canOpen(1) or self:canOpen(2) or self:canDraw(1) or self:canDraw(2) then
    	return true
    end
	return false
end

function acGermancardVoApi:canOpen(idx)
    local vo=self:getAcVo()
    if vo and vo.ot and vo.ot[idx] and vo.recharge then
        local canOpen=(vo.ot[idx]==0 and vo.gem>=vo.recharge[idx])--未开启，钻石达标
        return canOpen
    else
        return false
    end
end

function acGermancardVoApi:canDraw(idx)
    local vo=self:getAcVo()
    if vo and vo.ot and vo.ot[idx] and vo.lt and vo.lt[idx] and vo.dayCount then
        local drawDay=G_getWeeTs(vo.lt[idx])
        local curDay=G_getWeeTs(base.serverTime)
        local isDraw=drawDay~=curDay--今天未领取
        local isOpen=(vo.ot[idx]~=0)--开启了
        local openDay=G_getWeeTs(vo.ot[idx])
        local openNum=(curDay-openDay)/3600/24+1
        local drawOver=(openNum<=vo.dayCount[idx])--还没领取完
        -- print(idx,"xxxxxxxxxxxxxxx")
        -- print(drawDay,curDay,"jjjjjjjjjjjj",isDraw,isOpen)
        -- G_dayin(G_getDate(vo.lt[idx]))
        -- G_dayin(G_getDate(base.serverTime))
        -- print("\n\n\n\n\n")
        return isDraw and isOpen and drawOver
    else
        return false
    end
end

function acGermancardVoApi:isOver()
    local vo=self:getAcVo()

    if vo and vo.lt and vo.dayCount then
        local curDay=G_getWeeTs(base.serverTime)
        local openDay1=G_getWeeTs(vo.ot[1])
        local openDay2=G_getWeeTs(vo.ot[2])
        local drawDay1=G_getWeeTs(vo.lt[1])
        local drawDay2=G_getWeeTs(vo.lt[2])

        local lastDay1=vo.dayCount[1]-(curDay-openDay1)/3600/24-1---剩余天数
        local lastDay2=vo.dayCount[2]-(curDay-openDay2)/3600/24-1---剩余天数
        local isOver1=(lastDay1<0)--领取结束了
        local isOver2=(lastDay2<0)--领取结束了
        local isDraw1=drawDay1==curDay--今天领取了
        local isDraw2=drawDay2==curDay--今天领取了
        local isOpen1=(vo.ot[1]~=0)--开启了
        local isOpen2=(vo.ot[2]~=0)--开启了
        -- print("lastDay1...",lastDay1,"lastDay2...",lastDay2,"curDay...",curDay,"lastDay1...",lastDay1,"lastDay2...",lastDay2)
        --两个都开启了
        if isOpen1 and isOpen2 then
            --都超过了领取时间
            if isOver1 and isOver2 then 
                -- print("a1")
                return true,true
            end
            --都为领取最后一天，但是最后一天领取完了，关闭
            if lastDay1==0 and lastDay2==0 and isDraw1 and isDraw2 then 
                -- print("a12")
                return true
            end
            --第一个超出时间，第二个最后一天领取了，关闭
            if isOver1 and lastDay2==0 and isDraw2 then 
                -- print("a13")
                return true
            end
            --第2个超出时间，第1个最后一天领取了，关闭
            if isOver2 and lastDay1==0 and isDraw1 then 
                -- print("a4")
                return true
            end
        end
        return false
    else
        -- print("a5",vo.recharge)
        if vo and vo.recharge==nil then
            return true
        end
        return false
    end
end

function acGermancardVoApi:isToday()
    local vo=self:getAcVo()
	local isToday=false
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGermancardVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGermancardVoApi:dispose()
end