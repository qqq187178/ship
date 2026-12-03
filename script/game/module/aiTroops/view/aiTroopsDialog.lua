aiTroopsDialog=commonDialog:new()

function aiTroopsDialog:new(tabType)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        tabType = tabType,

        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
   
    require "luascript/script/game/module/aiTroops/view/aiTroopsTab1"
    require "luascript/script/game/module/aiTroops/view/aiTroopsTab2"
    require "luascript/script/game/module/aiTroops/view/aiTroopsTab3"
    require "luascript/script/game/module/aiTroops/view/aiTroopsSelectTankDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsInfoDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsUpgradeDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsXiLianDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsXiLianInfoDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsJBInfoDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsXYDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsFJDialog"
    require "luascript/script/game/module/aiTroops/view/aiShowRewardDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsShowDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsInfoDialog2"
    require "luascript/script/game/module/aiTroops/view/aiTroopsQiangDuDialog"
    require "luascript/script/game/module/aiTroops/view/aiTroopsResetDialog"


    return nc
end

function aiTroopsDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function aiTroopsDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops6.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.tabType == nil then
        self.tabType = 0
    end
    self:tabClick(self.tabType)
end

function aiTroopsDialog:tabClick(idx,isEffect)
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

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            AITroopsFleetVoApi:updateVo(sData.data)

            callBack()

            if idx==1 then
                if aiTroopsGuideMgr.isGuiding == true then
                    aiTroopsGuideMgr:toNextStep()
                end
            end
        end
    end
    socketHelper:aitroop_init(realSwitchSubTab)
end

function aiTroopsDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function aiTroopsDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function aiTroopsDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=aiTroopsTab1:new()
      elseif(tabType==2)then
        tab=aiTroopsTab2:new()
      else
        tab=aiTroopsTab3:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3 do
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

function aiTroopsDialog:tick()
    if self.acTab1 then
        self.acTab1:tick()
    end
end

function aiTroopsDialog:dispose()

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil
end
