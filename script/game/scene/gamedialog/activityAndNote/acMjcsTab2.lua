acMjcsTab2={
}

function acMjcsTab2:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    -- self.state = 0 

    return nc;
end

function acMjcsTab2:init( parent )
	self.bgLayer=CCLayer:create()
    self.parent=parent

	-- 活动时间
 	-- local acTimeLb=GetTTFLabel(acMjcsVoApi:getTimeStr(),22,true)
	-- acTimeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-185))
	-- acTimeLb:setColor(G_ColorYellowPro)
	-- self.bgLayer:addChild(acTimeLb)
    -- self.acTimeLb=acTimeLb
    local sy = G_SH - 160
    local fontSize = G_getLS(20, 18)
    local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy -5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_VisibleSizeWidth - 40 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acMjcsVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})


	-- i
	G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 10, G_getH(timebg)/2), 2, "activity_mjcs_tab2_info", {childNum=5, anchorCcp=ccp(1, 0.5)})


	-- 任务列表
    self:refreshTaskList()
    self.cellNum = acMjcsVoApi:taskListNum()
    self.cellHeight = 150
    self.tvWidth = G_VisibleSizeWidth-40
    self.tvHeight = G_VisibleSizeHeight - 250

    

    local pos = ccp(20,20)
    local function nilFunc( ... )
    end
    -- local tbBg = LuaCCScale9Sprite:createWithSpriteFrameName("rankKuang.png",CCRect(15,15,2,2),nilFunc)
    -- tbBg:setContentSize(CCSizeMake(self.tvWidth,self.tvHeight))
    -- tbBg:setAnchorPoint(ccp(0,0))
    -- tbBg:setPosition(pos)
    -- self.bgLayer:addChild(tbBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(pos)
    self.bgLayer:addChild(self.tv)

    --以下代码处理上下遮挡层
    local function forbidClick()
   
    end
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    self.topforbidSp:setAnchorPoint(ccp(0,0))
    local topY
    local topHeight
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        topY=tvY+self.tv:getViewSize().height
        topHeight=G_VisibleSizeHeight-topY
    else
        topHeight=0
        topY=0
    end
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
    self.topforbidSp:setPosition(0,topY)
    self.bgLayer:addChild(self.topforbidSp)

    self:resetForbidLayer()
    self.topforbidSp:setVisible(false)

	return self.bgLayer
end

function acMjcsTab2:resetForbidLayer()
   if(self.tv~=nil)then
     local tvX,tvY=self.tv:getPosition()
   else
     -- 如果没有self.tv 将遮罩移出屏幕外防止干扰
     if self.topforbidSp then
        self.topforbidSp:setPosition(ccp(9999,0))
     end
   end
end

function acMjcsTab2:refreshTaskList()
    self.tasks=acMjcsVoApi:getSortTaskList()
end
    
function acMjcsTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 数据
        local vo = acMjcsVoApi:getAcVo()
        local task = self.tasks[idx+1] -- 任务配置
        local tid=task.id
        local info = vo.task[tid] -- 任务的后端数据
        local curDNum=info[2] -- 当前奖励领取次数（任务完成次数）
        local maxDNum=task.limit -- 任务完成次数上限
        local curNum=info[1] -- 任务总进度
        local maxNum -- 完成一次任务需要的进度
        if task.type ~= "fl" then
            maxNum=task.d1
            if curDNum>=maxDNum then
                curNum=maxNum
            else
                curNum=curNum-curDNum*maxNum
            end
        else
            maxNum=task.d2
        end
        local taskRwardList = acMjcsVoApi:taskList(tid) -- 任务奖励

        -- 背景
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtczyl_cell.png", CCRect(350,100,1,1), function () end)
        backSprie:setContentSize(CCSizeMake(self.tvWidth-10, self.cellHeight-5))
        backSprie:setPosition(ccp(5, self.cellHeight-5))
        backSprie:setAnchorPoint(ccp(0, 1))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(backSprie)

        local fontSize = G_getLS(22,18)

        -- 任务名字
        local taskName = ""
        if task.type == "fl" then
            local adjutantId = task.d1 -- 副官id
            local adjutantName = getlocal(heroAdjutantVoApi:getAdjutantName(adjutantId)) -- 副官名字
            local adjutantLv = task.d2 -- 副官等级
            taskName=G_getTaskName(task.type,{adjutantName, adjutantLv})
        else
            taskName=G_getTaskName(task.type,{FormatNumber(math.min(task.d1, curNum)),FormatNumber(maxNum)})
        end
        local taskNameLb = GetTTFLabelWrap(taskName, fontSize, CCSizeMake(G_getW(backSprie) - 20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        taskNameLb:setPosition(10, G_getH(backSprie)-5)
        taskNameLb:setAnchorPoint(ccp(0, 1))
        backSprie:addChild(taskNameLb, 1)

        -- 奖励展示
        local function checkTvScroll()
            if layerTv and layerTv:getScrollEnable() == true and layerTv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        for i = 1, #taskRwardList do
            if taskRwardList[i] then                  
                local icon, iconScale = G_getItemIcon(taskRwardList[i], 80, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 0))
                icon:setPosition(ccp(15 + (i - 1) * 90, 15))
                backSprie:addChild(icon, 1)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(taskRwardList[i].num), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)
            end
        end

        local judge = acMjcsVoApi:taskIsFinish(tid)
        -- 按钮
        local btnType = 3 --1前往 2可领取 3已领取
        local btnStr = getlocal("activity_hadReward") -- 已领取
        if judge == 0 then -- 领取
            btnStr = getlocal("daily_scene_get")
            btnType = 2
        elseif judge == 1 then -- 前往
            btnType = 1 --1前往 2可领取 3已领取
            btnStr = getlocal("activity_heartOfIron_goto")
        end
        
        local function listBtnCallback()
            PlayEffect(audioCfg.mouseClick)

            -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            --     if G_checkClickEnable()==false then
            --         do
            --             return
            --         end
            --     else
            --         base.setWaitTime=G_getCurDeviceMillTime()
            --     end

            -- end

            local function refreshFunc(reward)
                self:refreshTaskList()
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab2Reward(),2)

                G_dadian2("ac_mjcs_reward_3_"..tid, 1) -- 任务打点
                -- 此处加弹板
                if reward then
                    G_showRewardTip(reward, true)
                end
            end

            -- 兑换逻辑
            if acMjcsVoApi:taskIsFinish(tid)==0 then
                local type = 3
                acMjcsVoApi:socketMjcsTask(type,refreshFunc,tid)
            elseif acMjcsVoApi:taskIsFinish(tid)==1 then
                if task.type == "hx" then -- 活动内消费
                    if self.parent and self.parent.tabClick then
                        self.parent:tabClick(0)
                    end
                else
                    G_goToDialog(task.type, self.layerNum + 1, true)
                end
            end
        end
        local btnItem
        if btnType==1 then
            btnItem = GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn8.png", listBtnCallback, nil, " ", fontSize)
        else
            btnItem = GetButtonItem("ac_common_btn5.png","ac_common_btn6.png","ac_common_btn6.png", listBtnCallback, nil, " ", fontSize)
        end

        local btnMenu = CCMenu:createWithItem(btnItem);
        btnMenu:setPosition(ccp(490, 55))
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
        backSprie:addChild(btnMenu)
        if(btnType == 3)then --已领取
            btnItem:setEnabled(false)
        else
            btnItem:setEnabled(true)
        end
        
        -- 按钮文字
        local btnLabel = GetTTFLabel(btnStr, G_getLS(22,18))
        btnLabel:setAnchorPoint(ccp(0.5, 0.5))
        btnLabel:setPosition(490, 55)
        backSprie:addChild(btnLabel, 2)

        -- 完成次数
        -- local finishStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
        -- local finishLabel = GetTTFLabel(finishStr, G_getLS(22,18))
        -- finishLabel:setAnchorPoint(ccp(1, 0.5))
        -- finishLabel:setPosition(560, 100)
        -- backSprie:addChild(finishLabel, 2)

        return cell
    end
end

-- function acMjcsTab2:tick( ... )
-- 	if tolua.cast(self.acTimeLb,"CCLabelTTF") then
--     	self.acTimeLb:setString(acMjcsVoApi:getTimeStr())
--     end
-- end

function acMjcsTab2:updateUI( ... )
    self:refreshTaskList()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
    self.parent:setIconTipVisibleByIdx(acMjcsVoApi:tab2Reward(),2)
end

function acMjcsTab2:dispose( )
    self.layerNum = nil
    self.bgLayer = nil
    self.tv = nil
end