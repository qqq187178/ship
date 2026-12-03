acBjwzDialog=commonDialog:new()

function acBjwzDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
   
    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
    spriteController:addPlist("public/acBjwzTiny/acBjwzTiny.plist")
    spriteController:addTexture("public/acBjwzTiny/acBjwzTiny.pvr.ccz")
    return nc
end


function acBjwzDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height*1.5+5)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height*1.5+5)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acBjwzDialog:resetForbidLayer()

end


function acBjwzDialog:initView()
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    lineBg:setOpacity(0)
    self.bgLayer:addChild(lineBg)

    self:tabClick(0)
end

function acBjwzDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.bjwz then
            acBjwzVoApi:updateData(sData.data.bjwz) 
            self:initView()
        end
    end
    socketHelper:bjwz_refresh(realSwitchSubTab)
end

function acBjwzDialog:tabClick(idx,isEffect)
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
            callBack()

end

function acBjwzDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acBjwzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acBjwzDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acBjwzTab1:new()
      elseif(tabType==2)then
        tab=acBjwzTab2:new()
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
                    self["acTab"..tabType]:updateUI()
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

function acBjwzDialog:tick()
    if acBjwzVoApi:acIsStop()==true then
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

function acBjwzDialog:fastTick(fT)
    if self.acTab1 and self.acTab1.updateUI then
        self.acTab1:fastTick(fT)
    end
end

function acBjwzDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    elseif self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acBjwzDialog:refreshIconTipVisible()
end

function acBjwzDialog:dispose()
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

    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
    spriteController:removePlist("public/acBjwzTiny/acBjwzTiny.plist")
    spriteController:removeTexture("public/acBjwzTiny/acBjwzTiny.pvr.ccz")
end
