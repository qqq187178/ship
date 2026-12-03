acHglxDialog=commonDialog:new()

function acHglxDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tickNum=0
    self.refreshNum=0
    self.sIdx_tab3=3
    G_ap("public/acAnniversary3")
    G_ap("public/achglx/acHglx2")
    self.btnLayerNum = 15
    return nc
end

function acHglxDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acHglxDialog:getTabBtnPic(tabNum)
    if acHglxVoApi:getUiVersion() == 2 then
        return "newYear_btn_circle.png","newYear_btnDown_circle.png"
    elseif acHglxVoApi:getUiVersion() == 3 then
        return "tabBtnSmall.png","tabBtnSmall_Selected.png"
    end
    return "ac_cpem_tab2.png","ac_cpem_tab1.png"
end

function acHglxDialog:resetTab()
    local index=0
    local sx=self.allTabs[1]:getContentSize().width*0.5+20
    local sy=G_VisibleSizeHeight-100
    local uiVersion = acHglxVoApi:getUiVersion()
    if uiVersion == 2 then
        sy = sy + 5
    elseif uiVersion == 3 then
        sy = sy - 15
    end
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(sx,sy)
        elseif index==1 then
            tabBtnItem:setPosition(G_VisibleSizeWidth*0.5,sy)
        elseif index==2 then
            tabBtnItem:setPosition(G_VisibleSizeWidth - sx,sy)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        if uiVersion == 2 then
            if index == self.selectedTabIndex then
                tabBtnLabel:setColor(ccc3(243,209,92))
            else
                tabBtnLabel:setColor(ccc3(163,95,15))
            end
        end
        index=index+1
        tabBtnItem:getParent():setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function acHglxDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx

            self.refreshNum=0
            if idx~=2 then
                self.tickNum=0
                self.refreshItem=nil
            end
            self:refreshUI()
        else
            v:setEnabled(true)
        end
    end
end

function acHglxDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            if idx == 2 then
                self.banner:setVisible(false)
            else
                self.banner:setVisible(true)
            end
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if acHglxVoApi:getUiVersion() == 2 then
                tabBtnLabel:setColor(ccc3(243,209,92))
            end
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if acHglxVoApi:getUiVersion() == 2 then
                tabBtnLabel:setColor(ccc3(163,95,15))
            end

         end
    end
end

function acHglxDialog:showDialog(layerNum)
    local function callFun()
        self.isToday=acHglxVoApi:isToday()

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acCpem.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglx.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglxMap.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight3.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight4.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight5.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight6.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newTopImages.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        -- G_closeAllCommonDialog()
        local openDialog=acHglxDialog:new()
        local tabTb = {getlocal("ac_hglx_tab1"),getlocal("ac_hglx_tab2"),getlocal("ac_hglx_tab3")}
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_hglx_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hglx then
            acHglxVoApi:updateData(sData.data.hglx)
            callFun()
        end
    end
    socketHelper:hglx_refresh(realSwitchSubTab)
end

function acHglxDialog:initTableView()
    local vo=acHglxVoApi:getAcVo()
    self.bkgW=G_VisibleSizeWidth--608
    self.bkgH=G_VisibleSizeHeight--885

    -- local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    -- blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    -- blackBkg:setAnchorPoint(ccp(0,0))
    -- blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- blackBkg:setOpacity(220)
    -- blackBkg:setPosition(ccp(0,0))
    -- self.bgLayer:addChild(blackBkg)

    local maskH=(G_VisibleSizeHeight-self.bkgH)*0.5
    local topH=maskH+120
    -- local maskBkg_top = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    -- maskBkg_top:setContentSize(CCSizeMake(G_VisibleSizeWidth,topH))
    -- maskBkg_top:setAnchorPoint(ccp(0,0))
    -- maskBkg_top:setPosition(0,G_VisibleSizeHeight-topH)
    -- maskBkg_top:setOpacity(0)
    -- self.bgLayer:addChild(maskBkg_top,30)
    -- maskBkg_top:setTouchPriority(-(self.layerNum-1)*20-5)

    local maskBkg_bottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg_bottom:setContentSize(CCSizeMake(G_VisibleSizeWidth,maskH))
    maskBkg_bottom:setAnchorPoint(ccp(0,1))
    maskBkg_bottom:setPosition(0,maskH)
    maskBkg_bottom:setOpacity(0)
    self.bgLayer:addChild(maskBkg_bottom,30)
    maskBkg_bottom:setTouchPriority(-(self.layerNum-1)*20-5)

    local bkg
    if acHglxVoApi:getUiVersion() == 2 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bkg = LuaCCScale9Sprite:create("public/newYear_bigBg.jpg",CCRect(0, 0, 640, 960),CCRect(320, 940, 1, 1),function()end)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    elseif acHglxVoApi:getUiVersion() == 3 then
        bkg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(0, 0, 640, 960),function()end)
        bkg:setOpacity(0)
        self.banner = G_addSp(self.bgLayer,ccp(0,G_SH-80),"ac_hglx_banner.png",{anchorCcp=ccp(0,1),childNum=0,layerNum=self.layerNum,touchNum=4})
    else
        bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80, 1, 1),function()end)
    end
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)
    self.bkg=bkg

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    maskBkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH-120))
    maskBkg:setAnchorPoint(ccp(0,0))
    maskBkg:setPosition(ccp(9999,0))
    maskBkg:setOpacity(200)
    self.bkg:addChild(maskBkg,30)
    maskBkg:setTouchPriority(-(self.layerNum-1)*20-15)
    maskBkg:setIsSallow(true)
    self.maskBkg=maskBkg

    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width*0.5,maskBkg:getContentSize().height*0.5))
    maskBkg:addChild(maskLb)

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- self.bgLayer:setOpacity(0)
    -- self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("activity_hglx_title"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    self.bkg:addChild(tlb)

    -- local function cfun()
    --     self:close()
    -- end
    -- local cBtnItem
    -- local cBtnX,cBtnY
    -- if acHglxVoApi:getUiVersion() == 2 then
    --     cBtnItem=GetButtonItem("newYear_btn_close.png","newYear_btnDown_close.png","newYear_btnDown_close.png",cfun)
    --     cBtnX,cBtnY = self.bkgW,self.bkgH-1
    -- else
    --     cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
    --     cBtnX,cBtnY = self.bkgW-35,self.bkgH-5
    -- end
    -- cBtnItem:setAnchorPoint(ccp(1,1))
    -- local cBtn = CCMenu:createWithItem(cBtnItem)
    -- cBtn:setPosition(cBtnX,cBtnY)
    -- cBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    -- bkg:addChild(cBtn,2)

    -- local function touch(tag,object)
    --     local tabStr={""}
    --     if self.selectedTabIndex==0 then
    --         tabStr={"\n",getlocal("ac_hglx_tab1_info3"),"",getlocal("ac_hglx_tab1_info2"),"",getlocal("ac_hglx_tab1_info1"),"\n"}
    --     elseif self.selectedTabIndex==1 then
    --         tabStr={"\n",getlocal("ac_hglx_tab2_info3"),"",getlocal("ac_hglx_tab2_info2"),"",getlocal("ac_hglx_tab2_info1"),"\n"}
    --     elseif self.selectedTabIndex==2 then
    --         local rewardTip = self:getRankRewardStr()
    --         tabStr={"\n",rewardTip,"\n",getlocal("award"),"\n",getlocal("ac_hglx_tab3_info3"),"",getlocal("ac_hglx_tab3_info2"),"",getlocal("ac_hglx_tab3_info1"),"\n"}
    --     end

    --     local sd=smallDialog:new()
    --     local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_getLS(20,16))
    --     sceneGame:addChild(dialogLayer,self.layerNum+1)
    --     dialogLayer:setPosition(ccp(0,0))
    -- end
    -- local menuItemDesc=GetButtonItem("acAnniversary3_info1.png","acAnniversary3_info2.png","acAnniversary3_info2.png",touch,nil,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(0,1))
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-6)
    -- menuDesc:setPosition(ccp(35, self.bkgH-10))
    -- bkg:addChild(menuDesc)

    self.tvH=self.bkgH
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,5))
    self.bkg:addChild(tv,5)
    self.tv=tv

    self:tabClick(0)

    return self.bgLayer
end

function acHglxDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bkgW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:dispose()
    if self.selectedTabIndex==0 then
        self:showTab1(cell)
    elseif self.selectedTabIndex==1 then
        self:showTab2(cell)
    elseif self.selectedTabIndex==2 then
        self:showTab3(cell)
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

function acHglxDialog:update()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        if acHglxVoApi:isOver()==true and self.selectedTabIndex~=2 then
            self.maskBkg:setPosition(ccp(0,0))
        else
            self.maskBkg:setPosition(ccp(9999,0))
        end
    end
end

function acHglxDialog:refreshUI()
    print("hxlx....refresh....")
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hglx then
            self.refreshNum=0
            acHglxVoApi:updateData(sData.data.hglx)
            self:update()
            if self.selectedTabIndex==2 then
                self:update_tab3(self.sIdx_tab3)
            end
        end
    end
    if self.selectedTabIndex==2 then
        socketHelper:hglx_rank(self.sIdx_tab3, realSwitchSubTab)
    else
        socketHelper:hglx_refresh(realSwitchSubTab)
    end
end

function acHglxDialog:tick()
    local vo=acHglxVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false or base.hglx==0 then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acHglxVoApi:isToday() then
            self.isToday=acHglxVoApi:isToday()
            self:refreshUI()
        end

        if acHglxVoApi:isOver()==true and self.selectedTabIndex~=2 then
            self.maskBkg:setPosition(ccp(0,0))
        else
            self.maskBkg:setPosition(ccp(9999,0))
        end

        self.refreshNum=self.refreshNum+1
        if self.refreshNum>30 then
            self:refreshUI()
        end

        if self.selectedTabIndex==2 then
            if self.tickNum  and self.refreshItem then
                if acHglxVoApi:isOver()==false then
                    self.tickNum=self.tickNum+1
                    if self.tickNum>5 then
                        self.refreshItem:setEnabled(true)
                    else
                        self.refreshItem:setEnabled(false)
                    end
                else
                    self.refreshItem:setEnabled(false)
                end
            end
        end
    end
end

function acHglxDialog:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acTopBkg.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/taskTab3Img.plist")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/acAnniversary3")
    G_rp("public/achglx/acHglx2")
    self=nil
end




