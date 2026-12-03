-- 福利折扣 任务页签
acFlzkTab2=commonDialog:new()

function acFlzkTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFlzkTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acFlzkTab2:initTableView()
    self.tvH = G_VisibleSizeHeight - 380
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 5))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    -- 一行描述
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, G_VisibleSizeHeight - 370), getlocal("ac_aliencampsite_tab2_desc"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
end

function acFlzkTab2:eventHandler(handler,fn,idx,cel)
    local vo = acFlzkVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return #cfg.taskList
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 150
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo = acFlzkVoApi:getAcVo()
        local taskTb = acFlzkVoApi:getTaskInfo()[idx+1]
        local cfg = taskTb.cfg
        local info = taskTb.info

        local taskbg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_flzk_task_bg.png", CCRect(14,14,1,1), function()end)
        taskbg:setContentSize(CCSizeMake(G_SW - 20, 140))
        taskbg:setPosition(ccp(10, 150))
        taskbg:setAnchorPoint(ccp(0, 1))
        cell:addChild(taskbg)   

        local bkgW = taskbg:getContentSize().width
        local bkgH = taskbg:getContentSize().height

        local taskNameBg = G_addSp(taskbg, ccp(0,125), "ac_flzk_task_titlebg.png", {anchorCcp=ccp(0, 0.5), childNum=1})    
        
        local para1
        if info[1] > cfg.value then
           para1 = cfg.value
        else
            para1 = info[1]
        end
    
        local taskName = G_getTaskName(cfg.task, {FormatNumber(para1),FormatNumber(cfg.value)}, "")
        G_addLb(taskNameBg, ccp(10,28), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})
    
        local rd = FormatItem(cfg.r, nil, true)
        local itemW1 = 70
        local midW1 = 10
        local sx = 60
    
        for k,v in pairs(rd) do
            local icon,iconScale
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),10))
            taskbg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
            end
       end

       local function drawFun(tag)
            local taskTb = acFlzkVoApi:getTaskInfo()[tag]
            local cfg = taskTb.cfg
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.flzk then
                    acFlzkVoApi:updateData(sData.data.flzk)
                    FormatItem2(sData.data.flzk.rewards, true, true)
                    G_dadian2("ac_flzk_task_"..cfg.index,1)
                    self:updateUI()
                end
            end
            socketHelper:flzk_task(realSwitchSubTab, cfg.index)
        end
        local function clickGoto()
            if cfg.task == "ms" then -- 任意内政官或技能升级一次
                G_goToDialog("ms_minister", self.layerNum+1, true)
            else
                G_goToDialog(cfg.task, self.layerNum+1, true)
            end
        end
        local canDraw = info[1] >= cfg.value and info[2] < 1
        if info[2] > 0 then
            local btn=G_addBtn(taskbg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_recieved"), "ac_flzk_btn_ln.png", "ac_flzk_btn_ln.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
            btn:setEnabled(false)
        elseif canDraw then
            G_addBtn(taskbg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_canRecieve"), "ac_flzk_btn_ln.png", "ac_flzk_btn_ln.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        else
            G_addBtn(taskbg, self.layerNum, ccp(bkgW-10, 25), getlocal("ac_yxrq_btn_goto"), "ac_flzk_btn_bn.png", "ac_flzk_btn_bn.png", clickGoto, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        end   
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acFlzkTab2:updateUI()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acFlzkTab2:dispose()
    self.allTaskList = nil
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

