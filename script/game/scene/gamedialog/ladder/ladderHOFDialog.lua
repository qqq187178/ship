--天梯名人堂面板
require "luascript/script/game/scene/gamedialog/ladder/ladderHOFDialogTab1"

ladderHOFDialog=commonDialog:new()
function ladderHOFDialog:new()
  local nc={}
  setmetatable(nc,self)
  self.__index=self
  self.tab1=nil
  self.tab2=nil
  self.layerTab1=nil
  self.layerTab2=nil
  return nc
end

function ladderHOFDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end

    self.allTabs = {}
    local tbArr={getlocal("ladderRank_title1"),getlocal("ladderRank_title2")}
    local itemArr = CCArray:create()
    for k,v in pairs(tbArr) do
        local function tabSubClick(tag)
            return self:tabClick(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("ladder_tab_btn.png","ladder_tab_btn_down.png","ladder_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*(0.5+(k-1)),56.5))
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,20,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(101)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("public/ladder/ladder_rank_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setScale((G_VisibleSizeHeight-180)/bgSp:getContentSize().height)
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-82))
    self.bgLayer:addChild(bgSp)

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)

    self:tabClick(1)

    self.panelLineBg:setVisible(false)

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
end

function ladderHOFDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)

    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx-1
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(283,247,255))
            end
        else
            v:setEnabled(true)
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(112,148,163))
            end
        end
    end
    self:getDataByType(idx)
end

function ladderHOFDialog:getDataByType(type)
    if(type==nil)then
        type=1
    end
    local selectedIndex = self.selectedIndex
    if(type==1)then
        if(self.tab1==nil)then
                self.tab1=ladderHOFDialogTab1:new(1)
                self.layerTab1=self.tab1:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab1)
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
                self.tab2=ladderHOFDialogTab1:new(2)
                self.layerTab2=self.tab2:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab2)
                if(self.selectedTabIndex==1)then
                    self:switchTab(2)
                end
        else
            self:switchTab(2)
        end
    end
end

function ladderHOFDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,2 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function ladderHOFDialog:tick()

end

function ladderHOFDialog:dispose()
  for i=1,2 do
      if (self["tab"..i]~=nil and self["tab"..i].dispose) then
          self["tab"..i]:dispose()
      end
  end
  self.tab1=nil
  self.tab2=nil
  self.layerTab1=nil
  self.layerTab2=nil

  CCTextureCache:sharedTextureCache():removeTextureForKey("public/ladder/ladder_rank_bg.jpg")
end