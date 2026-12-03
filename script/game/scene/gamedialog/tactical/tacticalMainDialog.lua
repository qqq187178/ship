--战术组件主面板
tacticalMainDialog=commonDialog:new()

function tacticalMainDialog:new(tabIndex,initUpType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.mainTab1=nil
    self.mainTab2=nil
    self.mainTab3=nil
    
    self.selectedTabIndex = tabIndex

    self.initUpType = initUpType--第一个页签升级还是升星

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    --资源增加加号
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/moreBtnImage.plist")

    G_ap("public/allianceDomain/allianceDomainImage2")

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tactical/tacticalImage1.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function tacticalMainDialog:resetTab()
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
    self:tabClick(self.selectedTabIndex,false)
end

function tacticalMainDialog:doUserHandler()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
end


function tacticalMainDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:tabClickColor(idx)
    self:switchTab(idx+1)
    self:resetForbidLayer()
end


function tacticalMainDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-170))
        self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 200))
        if (self.selectedTabIndex==2) then
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 100))
        else
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 30))
        end
    end
end


function tacticalMainDialog:switchTab(tabType)
   	if tabType==nil then
        tabType=1
    end
    if self["mainTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            require "luascript/script/game/scene/gamedialog/tactical/tacticalMainTab1"
            tab=tacticalMainTab1:new(self.initUpType)
            self.initUpType = nil
        elseif(tabType==2)then
            require "luascript/script/game/scene/gamedialog/tactical/tacticalMainTab2"
            tab=tacticalMainTab2:new()
        else
            require "luascript/script/game/scene/gamedialog/tactical/tacticalMainTab3"
            tab=tacticalMainTab3:new()
        end
        self["mainTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType])
    end
    for i=1,3 do
        if(i==tabType)then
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

--updateTab 1 组件操作 2 芯片  3 资源获取
function tacticalMainDialog:update(updateTab)
    for i=1,3 do
        if (updateTab== nil or updateTab == i) and self["mainTab"..i]~=nil then
           self["mainTab"..i]:update()
        end
    end
end

function tacticalMainDialog:tick()
    if self.mainTab3 then
        self.mainTab3:tick()
    end 
end

function tacticalMainDialog:dispose()
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/moreBtnImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/moreBtnImage.pvr.ccz")
    
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/allianceDomain/allianceDomainMiniMap")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/tactical/tacticalImage1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/tactical/tacticalImage1.png")
    for i=1,3 do
        if self["mainTab"..i]~=nil then
            self["mainTab"..i]:dispose()
        end
    end
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.mainTab1=nil
    self.mainTab2=nil
    self.mainTab3=nil 

    self.initUpType = nil
end
