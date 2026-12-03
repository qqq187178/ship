acWyjzDialog=commonDialog:new()

function acWyjzDialog:new(closeCallFunc)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self

    self.closeCallFunc=closeCallFunc

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acWyjz/acWyjz.plist")
    spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz2.plist")
    spriteController:addTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:addPlist("public/acWyjz/acWyjz3.plist")
    spriteController:addTexture("public/acWyjz/acWyjz3.pvr.ccz")
    G_ap("public/acZnjy/acZnjy",1)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acZnjy/acZnjy2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
   
    return nc
end

function acWyjzDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-320)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+25,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-320)
          self.tabBtnItem = tabBtnItem
          self:resetTip2()
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acWyjzDialog:resetTip2()
    local vo = acWyjzVoApi:getAcVo()
    G_removeRedPointSp(self.tabBtnItem)
    if vo.task == nil then
        return
    end
    for k, v in pairs(vo.task) do
        local taskPro = vo.task[k][1]-vo.task[k][2]*vo.acCfg.taskList[k].value
        local taskTar = vo.acCfg.taskList[k].value
        if taskPro > taskTar then
            taskPro = taskTar
        end
        if taskPro == taskTar and (vo.task[k][2] < vo.acCfg.taskList[k].limit) then
            G_addRedPointSp(self.tabBtnItem,ccp(G_getW(self.tabBtnItem)-10,G_getH(self.tabBtnItem)-10),1)
            break
        end
    end
end

function acWyjzDialog:initView()
    local vo = acWyjzVoApi:getAcVo()

    --屏蔽层
    local topForbidBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    topForbidBg2:setContentSize(CCSizeMake(G_SW,480))
    topForbidBg2:setVisible(false)
    topForbidBg2:setAnchorPoint(ccp(1,1))
    topForbidBg2:setPosition(G_SW,G_SH)--150
    self.bgLayer:addChild(topForbidBg2,21)

    local titleBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-5), "ac_wyjz_TitleBg.png", {anchorCcp=ccp(0.5,1)})
    --local titleLb = G_addLb(self.bgLayer, ccp(G_SW/2,G_SH-10), getlocal("activity_wyjz_title"), G_getLS(30,20), {anchorCcp=ccp(0.5,1)})

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.closeCallFunc then
            self.closeCallFunc()
        end
        self:close()
    end
    local closeBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    closeBkg:setContentSize(CCSizeMake(50, 50))
    closeBkg:setAnchorPoint(CCPointMake(1,1))
    closeBkg:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    closeBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    titleBg:addChild(closeBkg, 3)
    closeBkg:setOpacity(0)
    local closeBtnItem = GetButtonItem("ac_wyjz_closeBtn2.png", "ac_wyjz_closeBtn1.png", "ac_wyjz_closeBtn1.png", close, nil, nil, nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.closeBtn:setPosition(ccp(G_getW(titleBg) - 5, G_getH(titleBg)-10))
    titleBg:addChild(self.closeBtn, 3)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bannerPic =CCSprite:create("public/acWyjz/ac_wyjz_Banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bannerPic:setAnchorPoint(ccp(0.5,1))
    bannerPic:setPosition(G_SW/2, G_SH - 80)
    self.bgLayer:addChild(bannerPic,5)

    local timeBkg = G_addScale9Sp(bannerPic, ccp(G_getW(bannerPic)/2, (G_getH(bannerPic))), "ac_wyhd_grayBg.png", CCRect(1,1,1,1), CCSizeMake(G_getW(bannerPic) , 55), {anchorCcp=ccp(0.5,1)} )
    local timeLb1,timeLb2 = G_addAcTime(timeBkg, vo.st, vo.acEt, ccp(G_getW(timeBkg)/2, (G_getH(timeBkg)-5)), {anchorCcp=ccp(0.5,1),type=1,fsize=G_getLS(20,14)})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)
    G_addInfoBtn(bannerPic, self.layerNum, ccp(G_SW - 25, G_getH(bannerPic)-25), 4, "ac_wyjz_info",{touchNum=5, scale=1,childNum=5})

    local function showLog()--关闭界面的时候刷新
        local function requestCallback(logList)
            local function closeCallback()
                self:update()
            end
            local sd = acWyjzLogDialog:new()
            sd:init(self.layerNum+1,CCSizeMake(530, 740),logList, closeCallback)
        end
        acWyjzVoApi:log(requestCallback)
    end
    G_addBtn(bannerPic, self.layerNum, ccp(G_SW - 30, 35), nil, "ac_wyjz_log.png", "ac_wyjz_log.png", showLog, {anchorCcp=ccp(0.5,0.5)})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acWyjzDialog:initTableView()
    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:update()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("wyjz.main.refresh",refreshListener)

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wyjz then
            acWyjzVoApi:updateData(sData.data.wyjz) 
            self:initView()
        end
    end
    socketHelper:wyjz_refresh(realSwitchSubTab)
end

function acWyjzDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.wyjz then
    --         acWyjzVoApi:updata(sData.data.wyjz) 
            callBack()
    --     end
    -- end
    -- socketHelper:wyjz_getRank(realSwitchSubTab)
end

function acWyjzDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acWyjzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acWyjzDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acWyjzTab1:new()
      elseif(tabType==2)then
        tab=acWyjzTab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    --self["acTab"..tabType]:updateUI()
                end
        end
      else
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(999333,0))
          self["layerTab"..i]:setVisible(false)
        end
      end
    end
end

function acWyjzDialog:getTabBtnPic(tabNum,tabIndex)
    local vo=acWyjzVoApi:getAcVo()
    local btnPic1, btnPic2 = "ac_wyjz_OffTab.png","ac_wyjz_OnTab.png"
    return btnPic1, btnPic2
end
   
function acWyjzDialog:getTabLbColor(state) --1 未选中 2 选中
    if state == 1 then
        return ccc3(142,139,150)
    elseif state == 2 then
        return ccc3(253,247,173)
    end
end

function acWyjzDialog:tick()
    if acWyjzVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
    
end

function acWyjzDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acWyjzDialog:refreshIconTipVisible()

end

function acWyjzDialog:hideMainUI()

end

function acWyjzDialog:dispose()
    eventDispatcher:removeEventListener("wyjz.main.refresh",self.refreshListener)

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    spriteController:removePlist("public/acWyjz/acWyjz.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz2.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz2.pvr.ccz")
    spriteController:removePlist("public/acWyjz/acWyjz3.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz3.pvr.ccz")
    spriteController:removeTexture("public/acWyjz/ac_wyjz_Banner.jpg")

end
