acQshyTab2=commonDialog:new()

function acQshyTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQshyTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQshyTab2:initTableView()
    local vo=acQshyVoApi:getAcVo()
    G_addGroup_acTop(self.bgLayer, "qshy_tab2", self.layerNum, 2, vo.st, vo.et, 1)

    -- mid
    local midx=G_SW*0.5
    local midy=G_SH-340
    G_addSp(self.bgLayer, ccp(midx,midy), "qshy_p1.png" , {scale=0.4, anchorCcp=ccp(1,0.5)})
    self.hasLb=G_addLb(self.bgLayer, ccp(midx+5, midy), vo.djNum, 22, {anchorCcp=ccp(0,0.5)})

    -- tv
    self.tvLen=#acQshyVoApi:getTaskList()
    self.tvH=150
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 360 - 60), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 60))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acQshyTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.tvLen
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acQshyVoApi:getAcVo()
    local allCfg=acQshyVoApi:getTaskList()[idx+1]
    local cfg=allCfg.cfg
    local info=allCfg.info
    
    local curNum=info[1]
    local maxNum=cfg.value1
    local curDNum=info[2]
    local maxDNum=cfg.limit or 88888888
    if curDNum>=maxDNum then
        curNum=maxNum
    else
        curNum=curNum-curDNum*maxNum
    end

    local bkgPic="ac_jtczyl_cell.png"
    if idx==0 then
        bkgPic="ac_qshy_bkg.png"
    end

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic, CCRect(300,100,1,1), function () end)
    backSprie:setContentSize(CCSizeMake(G_SW - 40, self.tvH-5))
    backSprie:setPosition(ccp(20, self.tvH-5))
    backSprie:setAnchorPoint(ccp(0, 1))
    cell:addChild(backSprie)

    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height
    
    local taskName=G_getTaskName(cfg.type,{curNum,maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(22,18), CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    taskNameLb:setPosition(10, G_getH(backSprie)-5)
    taskNameLb:setAnchorPoint(ccp(0, 1))
    backSprie:addChild(taskNameLb)
    
    local function checkTvScroll()
        if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
            return true
        else
            return false
        end
    end
    
    local award = FormatItem(cfg.r)
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(15 + (j - 1) * 90, 15))
        backSprie:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        -- numLabel:setScale(1/iconScale)
        numLabel:setPosition(icon:getContentSize().width - 10, 15)
        icon:addChild(numLabel, 1)
    end
    
    local btnType = 1 --1前往 2可领取 3已领取 4购买
    local btnStr = getlocal("activity_heartOfIron_goto")
    if curNum>=maxNum and curDNum<maxDNum then -- 可领取且未领取
        local curNum=math.min(math.floor((info[1]-cfg.value1*info[2])/cfg.value1), maxDNum-curDNum)
        if curNum>0 then
            btnStr = getlocal("ac_allianceshare_lab4", {curNum})
        else
            btnStr = getlocal("daily_scene_get")
        end
        btnType = 2
    elseif curDNum>=maxDNum then --已领取
        btnStr = getlocal("activity_hadReward")
        btnType = 3
    end
    
    local function listBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        if(btnType == 1)then
            G_goToDialog(cfg.type, self.layerNum + 1, true)
        elseif(btnType == 2)then
            local function buyCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data then
                    G_dayin(sData.data.qshy)
                    acQshyVoApi:updateData(sData.data.qshy) 
                    FormatItem2(sData.data.qshy.reward, true, true)
                    self:updateUI()
                    
                    local drawNum=math.floor((info[1]-cfg.value1*info[2])/cfg.value1)
                    G_dadian2("ac_qshy_task"..cfg.index, drawNum)
                end
            end
            socketHelper:qshy_task(cfg.index, buyCallBack)
        end
    end
    local btnItem
    if btnType==1 then
        btnItem = GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png", listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem("acNszb_btn.png","acNszb_btnDown.png","acNszb_btnDown.png", listBtnCallback, nil, " ", G_getLS(22,18))
    end
    -- btnItem:setScaleX(140 / btnItem:getContentSize().width)
    -- btnItem:setScaleY(63 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(490, 45))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    backSprie:addChild(btnMenu)
    
    local btnLabel = GetTTFLabel(btnStr, G_getLS(25,20))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(490, 45)
    backSprie:addChild(btnLabel, 1)

    local btnStr = getlocal("ac_hdlz_lb1",{curDNum,maxDNum})
    if maxDNum==88888888 then
        btnStr=""
    end
    local btnLabel = GetTTFLabel(btnStr, G_getLS(22,18))
    btnLabel:setAnchorPoint(ccp(1, 0.5))
    btnLabel:setPosition(560, 100)
    backSprie:addChild(btnLabel, 1)
    
    if(btnType == 3)then --已领取
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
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

function acQshyTab2:updateUI()
    local vo=acQshyVoApi:getAcVo()
    if self and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self and self.hasLb then
        self.hasLb:setString(vo.djNum)
    end
end

function acQshyTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
