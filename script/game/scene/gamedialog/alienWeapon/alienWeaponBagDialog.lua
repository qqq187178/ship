alienWeaponBagDialog=commonDialog:new()

function alienWeaponBagDialog:new(tabIndex)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.bagTab1=nil--碎片仓库
    self.bagTab2=nil--材料仓库
    self.bagTab3=nil--兑换
    
    self.selectedTabIndex = tabIndex

    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    return nc
end

function alienWeaponBagDialog:resetTab()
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


function alienWeaponBagDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:tabClickColor(idx)
    self:switchTab(idx+1)
    self:resetForbidLayer()
end


function alienWeaponBagDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-170))
        self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 200))
        self.topforbidSp:setOpacity(180)
        if (self.selectedTabIndex==2) then
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 100))
        else
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 30))
        end
        self.bottomforbidSp:setOpacity(180)
    end
end


function alienWeaponBagDialog:switchTab(tabType)
   	if tabType==nil then
        tabType=1
    end
    if self["bagTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponBagTab1"
            tab=alienWeaponBagTab1:new()
        elseif(tabType==2)then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponBagTab2"
            tab=alienWeaponBagTab2:new()
        else
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponBagTab3"
            tab=alienWeaponBagTab3:new()
        end
        self["bagTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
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

--refrshType 1 分解碎片 2 武器合成  3 材料兑换
function alienWeaponBagDialog:refresh(refrshType)
    for i=1,3 do
        if self["bagTab"..i]~=nil then
            if (refrshType == 1 and i ~= 2) or (refrshType == 2 and i == 1) or (refrshType == 3 and i == 3) then
               self["bagTab"..i]:refresh()
            end
        end
    end
    
end

function alienWeaponBagDialog:dispose()
    for i=1,3 do
        if self["bagTab"..i]~=nil then
            self["bagTab"..i]:dispose()
        end
    end
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.bagTab1=nil--碎片仓库
    self.bagTab2=nil--材料仓库
    self.bagTab3=nil--兑换

    alienWeaponVoApi:clearAlienWeaponBagDialog()  

    spriteController:removePlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")  
end
