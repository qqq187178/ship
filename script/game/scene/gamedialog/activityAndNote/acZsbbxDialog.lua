acZsbbxDialog=commonDialog:new()

function acZsbbxDialog:new()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acZsbbx/acZsbbx.plist")
    spriteController:addTexture("public/acZsbbx/acZsbbx.pvr.ccz")
    spriteController:addPlist("public/acZsbbx/acZsbbx2.plist")
    spriteController:addTexture("public/acZsbbx/acZsbbx2.pvr.ccz")
    spriteController:addPlist("public/acBjwzTiny/acBjwzTiny.plist")
    spriteController:addTexture("public/acBjwzTiny/acBjwzTiny.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    self.btnLayerNum = 10
   
    return nc
end

function acZsbbxDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acZsbbxDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     elseif (self.selectedTabIndex==2) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
    --     end
    -- end
end

function acZsbbxDialog:initView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local vo = acZsbbxVoApi:getAcVo()

    --Banner 时间 infoBtn
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab1Banner =CCSprite:create("public/acZsbbx/ac_zsbbx_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1Banner:setAnchorPoint(ccp(0.5,1))
    tab1Banner:setPosition(G_SW/2,G_SH-80)--150 
    self.bgLayer:addChild(tab1Banner,1)

    local timeLb1 = G_addLb(tab1Banner, ccp(G_getW(tab1Banner)-10,G_getH(tab1Banner)-140), activityVoApi:getActivityTimeStr(vo.st, vo.st+24*60*60*vo.acCfg.storeDays-1), G_getLS(24,18), {anchorCcp=ccp(1,1)})
    local timetitle1 = G_addLb(timeLb1, ccp(0,25), getlocal("activity_timeLabel"), G_getLS(24,18), {anchorCcp=ccp(0,0)})
    local timeLb2 = G_addLb(tab1Banner, ccp(G_getW(tab1Banner)-10,G_getH(tab1Banner)-160-5-G_getH(timeLb1)), activityVoApi:getActivityTimeStr(vo.st+24*60*60*vo.acCfg.storeDays, vo.acEt), G_getLS(24,18), {anchorCcp=ccp(1,1)})
    local timetitle2 = G_addLb(timeLb2, ccp(0,25), getlocal("recRewardTime"), G_getLS(24,18), {anchorCcp=ccp(0,0)})

    local info = "ac_zsbbx_info"
    if vo.version == 2 then
        info = "ac_zsbbx_v2_info"
    end
    G_addInfoBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner)-10,G_getH(tab1Banner)-80), 5, info, {anchorCcp=ccp(1,1),paramTb={{},{vo.dimPercent*100},{},{},{}},sbv={{},{vo.dimPercent*100},{},{},{}}})

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function acZsbbxDialog:initTableView()
    self.myTime = base.serverTime
    self.refreshCount = 0
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zsbbx then
            acZsbbxVoApi:updateData(sData.data.zsbbx) 
            self:initView()
        end
    end
    socketHelper:zsbbx_refresh(realSwitchSubTab)
end

function acZsbbxDialog:tabClick(idx,isEffect)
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
    --     if ret==true and sData.data.zsbbx then
    --         acZsbbxVoApi:updata(sData.data.zsbbx) 
            callBack()
    --     end
    -- end
    -- socketHelper:zsbbx_getRank(realSwitchSubTab)
end

function acZsbbxDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acZsbbxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acZsbbxDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acZsbbxTab1:new()
      elseif(tabType==2)then
        tab=acZsbbxTab2:new()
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

function acZsbbxDialog:tick()
    if acZsbbxVoApi:acIsStop()==true then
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
    if self.myTime~= nil and G_isToday(self.myTime) == false then
        if self.refreshCount < 5 then
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.zsbbx then
                    acZsbbxVoApi:updateData(sData.data.zsbbx) 
                    self:update()
                    self.refreshCount = self.refreshCount + 1
                end
            end
            socketHelper:zsbbx_refresh(realSwitchSubTab)
        end
    end
end

function acZsbbxDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acZsbbxDialog:refreshIconTipVisible()
end

function acZsbbxDialog:dispose()
    spriteController:removePlist("public/acZsbbx/acZsbbx.plist")
    spriteController:removeTexture("public/acZsbbx/acZsbbx.pvr.ccz")
    spriteController:removePlist("public/acZsbbx/acZsbbx2.plist")
    spriteController:removeTexture("public/acZsbbx/acZsbbx2.pvr.ccz")
    spriteController:removeTexture("public/acZsbbx/ac_zsbbx_banner.jpg")
    spriteController:removePlist("public/acBjwzTiny/acBjwzTiny.plist")
    spriteController:removeTexture("public/acBjwzTiny/acBjwzTiny.pvr.ccz")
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
end
