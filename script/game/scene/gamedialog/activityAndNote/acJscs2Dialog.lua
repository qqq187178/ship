acJscs2Dialog=commonDialog:new()

function acJscs2Dialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    spriteController:addPlist("public/armyUniform/armyUniformImage.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    spriteController:addPlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    spriteController:addPlist("public/acJscs2/acJscs2.plist")
    spriteController:addTexture("public/acJscs2/acJscs2.pvr.ccz")
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acJscs2Dialog:resetTab()
    local vo=acJscs2VoApi:getAcVo()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
          if vo.task then
            local curNum = vo.task[1][1][1]
            local rewardCount = vo.task[1][1][2]
            local canRewardNum = math.floor((curNum - rewardCount * vo.acCfg.taskList[1][1].value)/vo.acCfg.taskList[1][1].value)
            local canRewardMin = 7--从1开始 为任务的index
            local canRewardMax = 7--可达成的任务目标 最大为7
            local canGetReward = false
            for k, v in pairs(vo.task[2]) do
                if v[2] == 0 then
                    canGetReward = true
                    canRewardMin = k
                    break
                end
            end
            for k, v in pairs(vo.acCfg.taskList[2]) do
                if curNum < v.value then
                    
                    canRewardMax = k
                    break
                end
            end
            G_addRedPointSp(tabBtnItem,ccp(285,60))
            if canRewardNum == 0 and canRewardMin == canRewardMax then
                G_removeRedPointSp(tabBtnItem)
            elseif (canGetReward == false and canRewardMin == 7) then
                G_removeRedPointSp(tabBtnItem)
            end
          end
          
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acJscs2Dialog:resetForbidLayer()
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

function acJscs2Dialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jscs2 then
            acJscs2VoApi:updateData(sData.data.jscs2) 
            self:initView()
        end
    end
    socketHelper:jscs2_refresh(realSwitchSubTab)
end

function acJscs2Dialog:initView()
    
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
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
    self.bgLayer:addChild(lineBg)

    self:tabClick(0)
end

function acJscs2Dialog:tabClick(idx,isEffect)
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
    --     if ret==true and sData.data.jscs2 then
    --         acJscs2VoApi:updata(sData.data.jscs2) 
            callBack()
    --     end
    -- end
    -- socketHelper:jscs2_getRank(realSwitchSubTab)
end

function acJscs2Dialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJscs2Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJscs2Dialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acJscs2Tab1:new()
      elseif(tabType==2)then
        tab=acJscs2Tab2:new()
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

function acJscs2Dialog:tick()
    if acJscs2VoApi:acIsStop()==true then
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

function acJscs2Dialog:update()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acJscs2Dialog:refreshIconTipVisible()
end

function acJscs2Dialog:dispose()
    spriteController:removePlist("public/armyUniform/armyUniformImage.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    spriteController:removePlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    spriteController:removePlist("public/acJscs2/acJscs2.plist")
    spriteController:removeTexture("public/acJscs2/acJscs2.pvr.ccz")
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

function acJscs2Dialog:resetRed(idx,red)
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if k == idx then
            G_addRedPointSp(tabBtnItem,ccp(285,60))
         end
        if k == idx and red ==false then
            G_removeRedPointSp(tabBtnItem)
        end
    end
end