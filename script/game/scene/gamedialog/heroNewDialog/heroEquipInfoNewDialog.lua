
heroEquipInfoNewDialog=smallDialog:new()

function heroEquipInfoNewDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      dialogLayer,         --对话框层
      bgSize,
      isTouch,
      isUseAmi,
      refreshData={},     --需要刷新的数据
      message,
      isSizeAmi,
    }
    setmetatable(nc,self)
    self.__index=self
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/createRoleImage.plist")

    return nc
end

function heroEquipInfoNewDialog:init(vo,layerNum,parent,Idx,selectedIndex,heroVoList)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true
    self.heroVo=vo
    self.parent=parent
    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList
    self.equipIdx=Idx

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(540,480)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    -- 背景遮罩
    local function touchLuaSpr()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    
    self:refreshUI()
end

function heroEquipInfoNewDialog:initCommon()
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHander)
    dialogBg:setContentSize(self.bgSize)
    dialogBg:setPosition(self.dialogLayer:getPositionX()+self.bgSize.width/2,self.dialogLayer:getPositionY()+self.bgSize.height/2)
    self.bgLayer:addChild(dialogBg)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
           closeCallBack()
        end
        
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    -- 标题
    local addTx=0
    if G_isLongLanguage()==true then
        addTx=50
    end
    local titleLb=GetTTFLabel(getlocal("newhero_equip_info_title"),30)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2-addTx,self.bgSize.height-titleLb:getContentSize().height/2-25))
    self.bgLayer:addChild(titleLb,2)

    -- 背景
    local function cellClick()    
    end
    local capInSet = CCRect(20, 20, 10, 10);
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),cellClick)
    backSprie:setContentSize(CCSizeMake(486, 240))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(backSprie)
    backSprie:setAnchorPoint(ccp(0.5,1))

    local iconSize = CCSizeMake(100,100)
    local function showEquipItem(i,v)
        local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,touchHander,nil,self.heroVo.productOrder)    
        equipBgSp:setAnchorPoint(ccp(0.5,0.5))
        equipBgSp:setPosition(ccp(195,self.bgLayer:getContentSize().height-165))
        self.bgLayer:addChild(equipBgSp,7)
        -- equipBgSp:setTag(i+100)
        -- equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        -- equipBgSp:setScale(0.9)
        return equipBgSp
    end
    local equipIcon=showEquipItem(self.equipIdx,heroEquipVoApi:getHeroEidList()[self.equipIdx])
    
    local eid = heroEquipVoApi:getHeroEidList()[self.equipIdx]
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)

    local equipNameLb = GetTTFLabel(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),20)
    equipNameLb:setAnchorPoint(ccp(0,0.5))
    equipNameLb:setPosition(ccp(260,self.bgLayer:getContentSize().height-142))
    self.bgLayer:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))
    
    local levelStr = getlocal("RankScene_level")..":"..lv.."/"..maxLv
    local equipLevelLb = GetTTFLabel(levelStr,20)
    equipLevelLb:setAnchorPoint(ccp(0,0.5))
    equipLevelLb:setPosition(ccp(260,self.bgLayer:getContentSize().height-180))
    self.bgLayer:addChild(equipLevelLb)

    local xOffsets={0,0}
    if G_isLongLanguage()==true then
        xOffsets={-20,20}
    end

    local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
    if attList and SizeOfTable(attList)>0 then
        for k,v in pairs(attList) do
            local propertyStr = v["lb"][1]..":+"..v.value
            if v["key"]~="first" then    
                propertyStr = v["lb"][1]..":+"..(v.value).."%"
            end
            local attLb = GetTTFLabel(propertyStr,20)
            attLb:setAnchorPoint(ccp(0,1))
            attLb:setPosition(ccp(100+(k-1)*200+xOffsets[k],self.bgLayer:getContentSize().height-265))
            self.bgLayer:addChild(attLb)  
        end
    end

    local lineSp=CCSprite:createWithSpriteFrameName("hero_new_line.png");
    lineSp:setAnchorPoint(ccp(0.5,0.5));
    lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-234));
    self.bgLayer:addChild(lineSp,1)

    -- 按钮
    local function callBack1()
        require "luascript/script/game/scene/gamedialog/heroNewDialog/heroEquipUpgradeNewDialog"
        local td = heroEquipUpgradeNewDialog:new()
        local layer = td:init(self.layerNum+1,self.equipIdx,self.selectedIndex,self.heroVoList,self)
        -- sceneGame:addChild(layer,self.layerNum+1)
    end
    local upgradeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack1,nil,getlocal("newhero_equip_upgrade_btn"),25)
    local upgradeBtn=CCMenu:createWithItem(upgradeItem)
    upgradeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    --upgradeBtn:setAnchorPoint(ccp(1,0.5))
    upgradeBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2-100,70))
    self.bgLayer:addChild(upgradeBtn)

    -- 按钮
    local function callBack2()
        require "luascript/script/game/scene/gamedialog/heroNewDialog/heroEquipAwakenNewDialog"
        local td = heroEquipAwakenNewDialog:new()
        local layer = td:init(self.layerNum+1,self.equipIdx,self.selectedIndex,self.heroVoList,self)
        -- sceneGame:addChild(layer,self.layerNum+1)
    end
    local awakenItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",callBack2,nil,getlocal("newhero_equip_awaken_btn"),25)
    local awakenBtn=CCMenu:createWithItem(awakenItem)
    awakenBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    --awakenBtn:setAnchorPoint(ccp(1,0.5))
    awakenBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2+100,70))
    self.bgLayer:addChild(awakenBtn)

    if heroEquipVoApi:checkIfCanUpOrJinjie(self.heroVo.hid,eid,self.heroVo.productOrder) then
        local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        tipSp:setAnchorPoint(CCPointMake(1,0.5))
        tipSp:setPosition(ccp(upgradeItem:getContentSize().width+10,upgradeItem:getContentSize().height-5))
        upgradeItem:addChild(tipSp)
        tipSp:setScale(0.7)
    end

    if heroEquipVoApi:checkIfCanAwaken(self.heroVo.hid,eid,self.heroVo.productOrder) then
        local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
        tipSp:setAnchorPoint(CCPointMake(1,0.5))
        tipSp:setPosition(ccp(awakenItem:getContentSize().width+10,awakenItem:getContentSize().height-5))
        awakenItem:addChild(tipSp)
        tipSp:setScale(0.7)
    end
end
 
function heroEquipInfoNewDialog:refreshUI()
    self.bgLayer:removeAllChildrenWithCleanup(true)
    self:initCommon()
    if self and self.parent then
        self.parent:refreshUI()
    end
end

function heroEquipInfoNewDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/createRoleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/createRoleImage.pvr.ccz")
    -- self.parent:refreshTv()
    -- self.expandIdx=nil
end


