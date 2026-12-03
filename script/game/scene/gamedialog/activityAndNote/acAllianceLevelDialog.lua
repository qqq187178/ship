-- 军团冲级送礼
acAllianceLevelDialog=commonDialog:new()

function acAllianceLevelDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum

    self.desTab = nil
    self.desLayer = nil
    self.rankTab = nil
    self.rankLayer = nil

    self.getTimes = 0

    spriteController:addPlist("public/acAllianceLevel/acAllianceLevel.plist")
    spriteController:addTexture("public/acAllianceLevel/acAllianceLevel.pvr.ccz")

    return nc
end

function acAllianceLevelDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-300)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-300)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index=index+1
    end
end

function acAllianceLevelDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:initBanner()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setVisible(false)

    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acAllianceLevelDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 4
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize =CCSizeMake(400,180)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    end
end

-- banner
function acAllianceLevelDialog:initBanner()
    local sy=G_SH-80
    local bkgStr = "public/acAllianceLevel/ac_allianceLevel_banner.jpg"
    local banner = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_SW*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=11})
    local bgW = G_getW(banner)
    local bgH = G_getH(banner)

    -- 动画
    local effSp = G_addOneEff(banner, ccp(-8, -23), 10, "ac_allianceLevel_bannerBuild_eff_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=1})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    effSp:setScale(1.25)

    local startX = 0
    local startY = bgH/2

    local saoguangSp=CCSprite:createWithSpriteFrameName("ac_allianceLevel_bannerEff.png")
    local targetX = bgW + G_getW(saoguangSp)
    saoguangSp:setAnchorPoint(ccp(1, 0.5))
    saoguangSp:setPosition(ccp(startX, startY))
    saoguangSp:setScale(bgH/G_getH(saoguangSp))
    banner:addChild(saoguangSp, 5)

    local function moveFunc()
        if saoguangSp then
            saoguangSp:setPositionX(startX)
        end
    end
    local bgMove = CCMoveTo:create(3, ccp(targetX, startY))
    local callFunc = CCCallFuncN:create(moveFunc)
    local acArr = CCArray:create()
    acArr:addObject(bgMove)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    saoguangSp:runAction(repeatForever)

    -- i
    local function touch(tag,object)
        self:openInfo()
    end

    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bgW - 10, bgH - 10))
    banner:addChild(menuDesc)

    -- 活动时间以及领奖时间
    local acVo = acAllianceLevelVoApi:getAcVo()
    local fontSize = G_getLS(20, 18)
    local timeLabel1, timeLabel2
    if acVo ~= nil then        
        -- 活动时间
        local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
        timeLabel1 = G_addWrapLb(banner, ccp(menuDesc:getPositionX() - G_getW(menuItemDesc) - 5, menuDesc:getPositionY() + 5), getlocal("activity_timeLabel").." : "..timeStr, fontSize, 500, {anchorCcp=ccp(1, 1), lbType="right", childNum = 2})
        
        -- 领奖时间
        local timeStr2=activityVoApi:getActivityRewardTimeStr(acVo.acEt,60,86400)
        timeLabel2 = G_addWrapLb(banner, ccp(timeLabel1:getPositionX(), timeLabel1:getPositionY() - G_getH(timeLabel1)), getlocal("recRewardTime").." : "..timeStr2, fontSize, 500, {anchorCcp=ccp(1, 1), lbType="right", childNum = 2})
        
    end
    
    -- 描述的文字背景
    local boxSp = G_addSp(banner, ccp(240, 15), "ac_allianceLevel_descBg.png", {anchorCcp=ccp(0, 0), childNum = 1})

    -- 描述
    G_addLabelView(banner, self.layerNum, ccp(245,20), CCSizeMake(350, 125), getlocal("activity_allianceLevel_acContent1").."\n"..getlocal("activity_allianceLevel_acContent2"), {fontsize=G_getLS(20,16), lbType="left",fColor=ccc3(255,255,255), childNum=2})

    return banner
end

function acAllianceLevelDialog:openInfo()
    local sd=smallDialog:new()
    local labelTab={"",getlocal("activity_allianceLevel_ruleTip"),"\n",getlocal("activity_allianceLevel_rule3"),"\n",getlocal("activity_allianceLevel_rule2"),"\n",getlocal("activity_allianceLevel_rule1")}
    local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
    sceneGame:addChild(dialogLayer,self.layerNum+1)
 end

function acAllianceLevelDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding() then --新手引导
        do
            return
        end
    end
    PlayEffect(audioCfg.mouseClick)
    if idx == 1 then
        local willReturn = false
        local buildVo=buildingVoApi:getBuildingVoByBtype(15)[1]--军团建筑
        if base.isAllianceSwitch==0 then
            -- 军团功能未开放
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_willOpen"),nil,self.layerNum + 1)
            willReturn = true
        elseif buildVo == nil or buildVo.status > 0  then
            -- 军团等级不足
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("activity_fbReward_lvLowTip"),nil,self.layerNum + 1)
            willReturn = true
        elseif allianceVoApi:isHasAlliance()==false then
            -- 玩家没有军团
            local function gotoAlliancePanel( ... )
                activityAndNoteDialog:gotoAlliance(false)
            end
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("activity_fbReward_noAllianceTip"),nil,self.layerNum + 1, nil, gotoAlliancePanel)
            willReturn = true
        end
        if willReturn == true then
            do
                self:tabClickColor(0) 
            return
            end
        end
    end
  
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            -- self:doUserHandler()            
        else
            v:setEnabled(true)
        end
    end
      
    if idx==1 then
        if self.rankLayer==nil then
            self.rankTab=acAllianceLevelTab2:new()
            self.rankLayer=self.rankTab:init(self.layerNum)
            self.bgLayer:addChild(self.rankLayer)
        else
            self.rankLayer:setVisible(true)
        end
          
          
        if self.desLayer ~= nil then
            self.desLayer:setVisible(false)
            self.desLayer:setPosition(ccp(10000,0))
        end
          
        self.rankLayer:setPosition(ccp(0,0))
              
    elseif idx==0 then
              
        if self.rankLayer~=nil then
            self.rankLayer:setPosition(ccp(999333,0))
            self.rankLayer:setVisible(false)
        end
          
        if self.desLayer==nil then
            self.desTab=acAllianceLevelTab1:new()
            self.desLayer=self.desTab:init(self.layerNum)
            self.bgLayer:addChild(self.desLayer)
        else
            self.desLayer:setVisible(true)
        end
  
        self.desLayer:setPosition(ccp(0,0))
    end
end

function acAllianceLevelDialog:tick()
    if acAllianceLevelVoApi:getEndTime() < base.serverTime then
        do 
            return
        end
    end
    local vo = acAllianceLevelVoApi:getAcVo()
    if acAllianceLevelVoApi.lastSt + 300 < base.serverTime and self.getTimes <= 2 then
        local function getList(fn,data)
            local ret,sData=base:checkServerData(data)
    
            if ret==true then
                PlayEffect(audioCfg.mouseClick)
    
                if sData ~= nil then
                    acAllianceLevelVoApi:updateRankList(sData, true)
                    acAllianceLevelVoApi:setLastSt()
                    self.getTimes = 0
                    self:update()
                end
              
            end
        end
        self.getTimes = self.getTimes + 1
        if self.getTimes > 2 then
            self.getTimes = 0
            acAllianceLevelVoApi:setLastSt()
        end
        local selfAlliance = allianceVoApi:getSelfAlliance()
        if selfAlliance ~= nil then
            print("*******acAllianceLevelDialog:tick2**********")
            socketHelper:getAllianceLevelList(selfAlliance.aid, getList)
        end
    end
end

function acAllianceLevelDialog:update()
    local acVo = acAllianceLevelVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        else -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self.desTab ~= nil then
                self.desTab:updateRewardBtn() -- 更新领奖按钮
            end
  
            if self.rankTab ~= nil and self.rankTab.tv ~= nil then
                self.rankTab.tv:reloadData()
            end
        end
    end 
end

function acAllianceLevelDialog:dispose()
    spriteController:removePlist("public/acAllianceLevel/acAllianceLevel.plist")
    spriteController:removeTexture("public/acAllianceLevel/acAllianceLevel.pvr.ccz")
    if self.desTab~=nil then
        self.desTab:dispose()
    end
    if self.rankTab~=nil then
        self.rankTab:dispose()
    end
    self.desTab = nil
    self.desLayer = nil
    self.rankTab = nil
    self.rankLayer = nil
    self.layerNum = nil
    self.getTimes = 0
    self=nil
end