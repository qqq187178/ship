alienWeaponUpgradeDialog=commonDialog:new()

function alienWeaponUpgradeDialog:new(wID,tabIndex,parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tab1 = nil
    self.tab2 = nil

    self.layerTab1=nil
    self.layerTab2=nil

    self.weaponID = wID
    
    self.weaponIcon = nil
    self.weaponNameLb = nil
    self.weaponNameArrow = nil
    self.weaponNextSLvLb = nil

    self.selectedTabIndex = tabIndex

    nc.parent = parent

    --将领图片，用到了其中的箭头
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    return nc
end

function alienWeaponUpgradeDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v

        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.topStartY = self.bgLayer:getContentSize().height-160
    self.topHeight = 240
    self.rightStartX = self.bgLayer:getContentSize().width * 0.4
    self:initTop()
    self:tabClick(self.selectedTabIndex,false)
end


function alienWeaponUpgradeDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:switchTab(idx)
        else
            v:setEnabled(true)
        end
    end
    self:resetForbidLayer()
end




function alienWeaponUpgradeDialog:initTop()    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local pageBg = CCSprite:create("public/alienWeapon/alienWeapon_upgradeBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    pageBg:setAnchorPoint(ccp(0.5,0.5))
    self.topHeight = pageBg:getContentSize().height
    -- pageBg:setScaleY(self.topHeight/pageBg:getContentSize().height)
    pageBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.topStartY - self.topHeight/2))
    self.bgLayer:addChild(pageBg,2)


    self.weaponIcon = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(self.weaponID))
    if self.weaponIcon == nil then
        self.weaponIcon = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
    end
    self.weaponIcon:setAnchorPoint(ccp(0.5,0))
    self.weaponIcon:setPosition(ccp(125,100))

    if self.weaponID == "aw33" then -- 底座偏在一侧特殊处理
        self.weaponIcon:setPosition(ccp(108,100))
    end
    if self.weaponID == "aw24" then
        self.weaponIcon:setPosition(ccp(105,100))
    end

    pageBg:addChild(self.weaponIcon)

    local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
    if weaponVo then
        -- 武器名称
        local nameStr = alienWeaponVoApi:getWeaponName(self.weaponID,weaponVo.sLv)
        -- self.weaponNameLb = GetTTFLabelWrap(nameStr,24,CCSizeMake(340,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        local color = alienWeaponVoApi:getWeaponLbColorByCfg(nil,self.weaponID)
        self.weaponNameLb = GetTTFLabelWrap(nameStr,G_t11,CCSizeMake(280,50),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        self.weaponNameLb:setAnchorPoint(ccp(0,0.5))
        self.weaponNameLb:setPosition(ccp(self.rightStartX,self.topStartY - pageBg:getContentSize().height/2 + 50 + self.weaponNameLb:getContentSize().height/2))
        self.bgLayer:addChild(self.weaponNameLb,4)
        self.weaponNameLb:setColor(color) 
        
        self.weaponNameArrow = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        self.weaponNameArrow:setAnchorPoint(ccp(0,0.5))
        self.weaponNameArrow:setPosition(ccp(self.rightStartX + self.weaponNameLb:getContentSize().width + 3,self.weaponNameLb:getPositionY()))
        self.bgLayer:addChild(self.weaponNameArrow,8)

        self.weaponNextSLvLb = GetTTFLabel("+"..(weaponVo.sLv+1),G_t11)
        self.weaponNextSLvLb:setAnchorPoint(ccp(0,0.5))
        self.weaponNextSLvLb:setPosition(ccp(self.weaponNameArrow:getPositionX() + self.weaponNameArrow:getContentSize().width + 3,self.weaponNameArrow:getPositionY()))
        self.bgLayer:addChild(self.weaponNextSLvLb,9)
        self.weaponNextSLvLb:setColor(color)
        

        local line = CCSprite:createWithSpriteFrameName("alienWeapon_wearLine.png")
        line:setAnchorPoint(ccp(0,0))
        line:setPosition(ccp(self.rightStartX - 10,self.topStartY - pageBg:getContentSize().height/2 + 40))
        self.bgLayer:addChild(line,5)


        local line2 = CCSprite:createWithSpriteFrameName("alienWeapon_wearLine.png")
        line2:setAnchorPoint(ccp(0,0))
        line2:setPosition(ccp(self.rightStartX - 10,self.topStartY - pageBg:getContentSize().height/2))
        self.bgLayer:addChild(line2,6)


        local line3 = CCSprite:createWithSpriteFrameName("alienWeapon_wearLine.png")
        line3:setAnchorPoint(ccp(0,0))
        line3:setPosition(ccp(self.rightStartX - 10,self.topStartY - pageBg:getContentSize().height/2 - 40))
        self.bgLayer:addChild(line3,7)

        -- self.rightStartX = self.bgLayer:getContentSize().width * 0.4
    end
end


function alienWeaponUpgradeDialog:switchTab(type)
    if type==0 then
        if self.layerTab1 == nil then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponUpgradeTab1"
            self.tab1 = alienWeaponUpgradeTab1:new(self.weaponID)
            self.layerTab1 = self.tab1:init(self.layerNum, self, self.topStartY, self.topHeight, self.rightStartX)
            self.bgLayer:addChild(self.layerTab1,5)
        else
            self.layerTab1:setPosition(ccp(0,0))
            self.layerTab1:setVisible(true)
        end

        if self.layerTab2 then
            self.layerTab2:setPosition(ccp(999999,0))
            self.layerTab2:setVisible(false)
        end

        self.weaponNameArrow:setVisible(false)
        self.weaponNextSLvLb:setVisible(false)

    elseif type==1 then
        if self.layerTab2 == nil then
            require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponUpgradeTab2"
            self.tab2 = alienWeaponUpgradeTab2:new(self.weaponID)
            self.layerTab2 = self.tab2:init(self.layerNum, self, self.topStartY, self.topHeight, self.rightStartX)
            self.bgLayer:addChild(self.layerTab2,6)
        else
            self.layerTab2:setPosition(ccp(0,0))
            self.layerTab2:setVisible(true)
        end

        if self.layerTab1 then
            self.layerTab1:setPosition(ccp(999999,0))
            self.layerTab1:setVisible(false)
        end

        local maxLv,limitType=alienWeaponVoApi:weaponAdvanceMaxLv(self.weaponID)
        local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
        if weaponVo and tonumber(weaponVo.sLv)<tonumber(maxLv) then
            self.weaponNameArrow:setPosition(ccp(self.rightStartX + self.weaponNameLb:getContentSize().width+3,self.weaponNameLb:getPositionY()))
            self.weaponNextSLvLb:setString("+"..(weaponVo.sLv+1))
            self.weaponNextSLvLb:setPosition(ccp(self.weaponNameArrow:getPositionX() + self.weaponNameArrow:getContentSize().width+3, self.weaponNameLb:getPositionY()))
            self.weaponNameArrow:setVisible(true)
            self.weaponNextSLvLb:setVisible(true)
        else
            self.weaponNameArrow:setVisible(false)
            self.weaponNextSLvLb:setVisible(false)
        end
    end
end

-- 升级成功添加粒子效果
function alienWeaponUpgradeDialog:playIconParticle()
    if self.weaponIcon then
        local pzFrameName = "alienWeaponUpgrade_1.png"
        local acSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,16 do
            local nameStr = "alienWeaponUpgrade_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        acSp:setAnchorPoint(ccp(0.5,0.5))
        acSp:setPosition(getCenterPoint(self.weaponIcon))
        self.weaponIcon:addChild(acSp)
        local function removeCallback( ... )
            acSp:stopAllActions()
            acSp:removeFromParentAndCleanup(true)
            acSp=nil
        end
        local removefunc = CCCallFunc:create(removeCallback)
        local sArr =CCArray:create()
        sArr:addObject(animate)
        sArr:addObject(removefunc)
        local seq = CCSequence:create(sArr)
        acSp:runAction(seq)
    end
end

function alienWeaponUpgradeDialog:tick()
end


function alienWeaponUpgradeDialog:refresh()
    local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
    if weaponVo then
        local nameStr = alienWeaponVoApi:getWeaponName(self.weaponID,weaponVo.sLv)
        self.weaponNameLb:setString(nameStr)
    end
    if self.tab1 then
        self.tab1:refresh()
    end

    if self.tab2 then
        self.tab2:refresh()
    end
    
    if self.selectedTabIndex == 1 then
        local maxLv,limitType=alienWeaponVoApi:weaponAdvanceMaxLv(self.weaponID)
        if tonumber(weaponVo.sLv)<tonumber(maxLv) then
            self.weaponNameArrow:setPosition(ccp(self.rightStartX + self.weaponNameLb:getContentSize().width+3,self.weaponNameLb:getPositionY()))
   
            self.weaponNextSLvLb:setString("+"..(weaponVo.sLv+1))
            self.weaponNextSLvLb:setPosition(ccp(self.weaponNameArrow:getPositionX() + self.weaponNameArrow:getContentSize().width+3, self.weaponNameLb:getPositionY()))
            self.weaponNameArrow:setVisible(true)
            self.weaponNextSLvLb:setVisible(true)
        else
            self.weaponNameArrow:setVisible(false)
            self.weaponNextSLvLb:setVisible(false)
        end
    end
end

function alienWeaponUpgradeDialog:closeParent()
    self:close()
    if self.parent then
        self.parent:closeParent()
    end
end

function alienWeaponUpgradeDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroImage.pvr.ccz")
    
    if self.tab1 then
        self.tab1:dispose()
    end

    if self.tab2 then
        self.tab2:dispose()
    end
    self.tab1 = nil
    self.tab2 = nil

    self.layerTab1=nil
    self.layerTab2=nil

    self.weaponID = nil
    self.weaponIcon = nil
    self.weaponNameLb = nil
    self.weaponNameArrow = nil
    self.weaponNextSLvLb = nil

    alienWeaponVoApi:clearAlienWeaponUpgradeDialog()
end
