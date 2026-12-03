alienWeaponStoneDialogTab1={}

function alienWeaponStoneDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bgLayer = nil
    nc.parent = nil
    nc.layerNum = nil

    nc.iconTab = {}   
    nc.selectWeaponIdx = 1
    nc.selectBorderSp = nil
    nc.showWeaponBgTb = {} -- 所有武器的背景容器
    nc.showEquipStoneBgTb = {} -- 所有武器宝石的背景容器

    nc.oneKeyEquipTime = {}

    return nc
end

function alienWeaponStoneDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local funcBg = CCSprite:create("public/alienStone/alien_stone_func_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    funcBg:setAnchorPoint(ccp(0.5,1))
    funcBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-145)
    self.bgLayer:addChild(funcBg)

    self:initTopContent()

    local function refreshListener(event,data)
        if data and data.tag then
            self:showEquipStone(data.tag,true)
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.stone.equip",refreshListener)

    return self.bgLayer
end

function alienWeaponStoneDialogTab1:initTopContent()
    local tankX = 0
    local tankY = 215
    local yOff = 50
    local topPosY = 0
    local bottomPosY = 0

    local function jumpToEquip()
        alienWeaponVoApi:showAlienWeaponMainDialog(self.layerNum,1,true)
        -- 跳转武器装备界面
        if self.parent and self.parent.close then
            self.parent:close()
        end
        
    end

    local function clickFunc(object,parm,tag)
        local wIdx = tag-10
        local wID = alienWeaponVoApi:getWeaponWearForShow(wIdx)
        if wID and wID~=0 then
        else
            jumpToEquip()
            do return end
        end
        if self.iconTab and self.iconTab[wIdx] then
            if self.selectWeaponIdx~=wIdx then
                self.selectWeaponIdx = wIdx
                if self.selectBorderSp then
                    self.selectBorderSp:setPosition(ccp(self.iconTab[wIdx]:getPositionX(),self.iconTab[wIdx]:getPositionY()))
                    self:showEquipStone(wIdx)
                end
            else 
                jumpToEquip()
                do return end
            end
        end
    end

    -- 排列按钮
    for i=0,1 do
        if i==0 then
            tankX = self.bgLayer:getContentSize().width - 60
        elseif i==1 then
            tankX = 60
        end
        for j=0,2 do
            local tag=((j+1)+(i*3))
            
            local bgSp1 = LuaCCSprite:createWithSpriteFrameName("blueBg.png",clickFunc)
            bgSp1:setPosition(tankX,self.bgLayer:getContentSize().height-tankY-bgSp1:getContentSize().height*j-yOff*j)
            bgSp1:setTouchPriority(-(self.layerNum-1)*20-5)
            bgSp1:setTag(10+tag)
            self.bgLayer:addChild(bgSp1,3)
            bottomPosY = bgSp1:getPositionY()
            self.showWeaponBgTb[tag] = bgSp1

            if tag==1 then
                topPosY = bgSp1:getPositionY()
            end

            local queueNum=CCSprite:createWithSpriteFrameName("troops_pos_"..tag..".png")
            queueNum:setAnchorPoint(ccp(0.5,0.5))
            queueNum:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
            bgSp1:addChild(queueNum)

            local fadeIn = CCFadeTo:create(1,80)
            local fadeOut = CCFadeTo:create(1,255)
            local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
            local repeatForever=CCRepeatForever:create(seq)
            queueNum:runAction(repeatForever)

            local wID = alienWeaponVoApi:getWeaponWearForShow(tag)
            if wID and wID~=0 then
                local weaponPic = alienWeaponVoApi:getWeaponPicById(wID)
                local weaponSp = CCSprite:createWithSpriteFrameName(weaponPic)
                weaponSp:setPosition(getCenterPoint(bgSp1))
                weaponSp:setScale(bgSp1:getContentSize().height/weaponSp:getContentSize().height)
                weaponSp:setTag(101)
                bgSp1:addChild(weaponSp)

                local wVo = alienWeaponVoApi:getWeaponVoById(wID)
                if wVo then
                    local lvLb = GetTTFLabel(G_LV()..wVo.lv,20)
                    lvLb:setAnchorPoint(ccp(0,1))
                    lvLb:setPosition(ccp(8,bgSp1:getContentSize().height-5))
                    lvLb:setTag(102)
                    bgSp1:addChild(lvLb)
                end

                alienWeaponStoneVoApi:addStoneIconOnWeapon(bgSp1,wID,3)
                
                -- 显示选择圈
                if self.selectBorderSp==nil then
                    self.selectBorderSp = LuaCCScale9Sprite:createWithSpriteFrameName("world_select_area.png",CCRect(28,28,2,2),function()end)
                    self.selectBorderSp:setContentSize(CCSizeMake(bgSp1:getContentSize().width+12,bgSp1:getContentSize().height+12))
                    self.selectBorderSp:setAnchorPoint(ccp(0.5,0.5))
                    self.selectBorderSp:setPosition(ccp(bgSp1:getPositionX(),bgSp1:getPositionY()))
                    self.bgLayer:addChild(self.selectBorderSp,10)

                    self.selectWeaponIdx = tag
                    self:showEquipStone(tag)
                end
            end
            self.iconTab[tag] = bgSp1
        end
    end

    local function onEquipFunc()
        local wID = alienWeaponVoApi:getWeaponWearForShow(self.selectWeaponIdx)
        -- 没有装备任何异星武器
        if wID and wID~=0 then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_no_weapon"),28)
            do return end
        end
        local stoneSlotNum = alienWeaponStoneVoApi:getWeaponStoneNum(wID)
        -- 可用宝石孔数为0
        if stoneSlotNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_no_stone_slot"),28)
            do return end
        end
        -- 一键装配冷却时间
        local equipNeedTime = 10
        if self.oneKeyEquipTime[wID]==nil then
            self.oneKeyEquipTime[wID] = 0
        end
        if (base.serverTime-self.oneKeyEquipTime[wID])<equipNeedTime then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_onekey_equip_time",{equipNeedTime-(base.serverTime-self.oneKeyEquipTime[wID])}),28)
        else
            local function equpCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_ok"),28)
                local wID = alienWeaponVoApi:getWeaponWearForShow(self.selectWeaponIdx)
                if wID and wID~=0 then
                    self:showEquipStone(self.selectWeaponIdx,true)
                end
                eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
            end
            self.oneKeyEquipTime[wID]=base.serverTime
            alienWeaponStoneVoApi:requestEquipOneKey(equpCallBack,wID)
        end
    end
    local equipItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onEquipFunc,nil,getlocal("aw_stone_equip_one_key"),25)
    equipItem:setScale(0.8)
    equipItem:setPosition(ccp(self.bgLayer:getContentSize().width/2-90,bottomPosY-40))

    local function onTakeOffFunc()
        local wID = alienWeaponVoApi:getWeaponWearForShow(self.selectWeaponIdx)
        if wID and wID~=0 then
            if alienWeaponStoneVoApi:getWeaponStoneNum(wID)<=0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_takeOff_no_equip"),28)
                do return end
            end
            local function takeOffCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_takeOff_ok"),28)
                self:showEquipStone(self.selectWeaponIdx,true)
                eventDispatcher:dispatchEvent("alienWeapon.stone.bagRefresh")
            end
            alienWeaponStoneVoApi:requestTakeOffOneKey(takeOffCallBack,wID)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_no_weapon"),28)
            do return end
        end
    end
    local takeOffItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onTakeOffFunc,nil,getlocal("aw_stone_take_off_one_key"),25)
    takeOffItem:setScale(0.8)
    takeOffItem:setPosition(ccp(self.bgLayer:getContentSize().width/2+90,bottomPosY-40))

    local btnMenu = CCMenu:createWithItem(equipItem)
    btnMenu:addChild(takeOffItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu)

end

function alienWeaponStoneDialogTab1:showEquipStone(tag,refresh)

    local centerBg
    if self.showEquipStoneBgTb[tag]==nil then
        centerBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        centerBg:setContentSize(CCSizeMake(400,200))
        centerBg:setAnchorPoint(ccp(0.5,0.5))
        centerBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-330))
        centerBg:setOpacity(255)
        self.bgLayer:addChild(centerBg)

        self.showEquipStoneBgTb[tag] = centerBg

        if refresh==nil then
            refresh = true
        end
    else
        centerBg = self.showEquipStoneBgTb[tag]
    end

    for k,v in pairs(self.showEquipStoneBgTb) do
        if k==tag then
            v:setPositionX(G_VisibleSizeWidth/2)
            v:setVisible(true)
        else
            v:setPositionX(-9999)
            v:setVisible(false)
        end
    end

    if refresh==true then
        centerBg:removeAllChildrenWithCleanup(true)
        local wID = alienWeaponVoApi:getWeaponWearForShow(tag)
        local stoneColorCfg = alienStoneCfg.fit[wID]
        if wID and wID~=0 and stoneColorCfg then
            -- 刷新武器上的宝石孔
            if self.showWeaponBgTb[tag] then
                alienWeaponStoneVoApi:addStoneIconOnWeapon(self.showWeaponBgTb[tag],wID,3)
            end
            local equipData = alienWeaponStoneVoApi:getEquipStone(wID)
            if equipData then
                local slotNum = SizeOfTable(equipData)
                local bgPosTb = G_getIconSequencePosx(2,125,centerBg:getContentSize().width/2,slotNum)
                local slotBgTb = {}
                for k,v in pairs(equipData) do
                    local function clickStoneSlotBg(object,name,tagIdx)
                        local sIdx = tagIdx-10
                        local stoneColor = stoneColorCfg.color[sIdx]
                        local slotUnLock,unLockLv = alienWeaponStoneVoApi:checkSlotUnLock(wID,stoneColor)
                        if slotUnLock==false then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_equip_color_lock",{getlocal("stone_name_color_"..stoneColor),unLockLv}),28)
                        else
                            if v~=0 then
                                local stoneVo = alienWeaponStoneVoApi:getStoneVoById(v)
                                alienWeaponStoneVoApi:showStoneInfoSmallDialog(self.layerNum+1,3,stoneVo,tag)
                            end
                            if self.parent and self.parent.clickStoneTab then
                                self.parent:clickStoneTab(1+stoneColor)
                            end
                        end
                        if slotBgTb[sIdx] then
                            local scale1 = CCScaleTo:create(0.1,0.95,0.95)
                            local scale2 = CCScaleTo:create(0.1,1,1)
                            local seq = CCSequence:createWithTwoActions(scale1,scale2)
                            slotBgTb[sIdx]:runAction(seq)
                        end
                    end
                    local slotBgSp = LuaCCSprite:createWithSpriteFrameName("alien_stone_slot_"..stoneColorCfg.color[k]..".png",clickStoneSlotBg)
                    slotBgSp:setAnchorPoint(ccp(0.5,0.5))
                    if k==2 then
                        slotBgSp:setPosition(bgPosTb[k],centerBg:getContentSize().height*3/4)
                    else
                        slotBgSp:setPosition(bgPosTb[k],centerBg:getContentSize().height/4)
                    end
                    slotBgSp:setTouchPriority(-(self.layerNum-1)*20-5)
                    slotBgSp:setTag(10+k)
                    centerBg:addChild(slotBgSp)
                    slotBgTb[k] = slotBgSp

                    if v~=0 then
                        local stoneVo = alienWeaponStoneVoApi:getStoneVoById(v)
                        local function clickIconFunc()
                        end
                        local iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo,true,true)
                        iconSp:setAnchorPoint(ccp(0.5,0.5))
                        iconSp:setPosition(ccp(slotBgSp:getContentSize().width/2,slotBgSp:getContentSize().height/2+10))
                        -- iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
                        slotBgSp:addChild(iconSp)

                        local lvLb = tolua.cast(iconSp:getChildByTag(11),"CCLabelTTF")
                        if lvLb then
                            lvLb:setPosition(ccp(iconSp:getContentSize().width/2,lvLb:getContentSize().height+10))
                        end

                        local effectBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
                        effectBg:setContentSize(CCSizeMake(slotBgSp:getContentSize().width-25,effectBg:getContentSize().height))
                        effectBg:setAnchorPoint(ccp(0.5,1))
                        effectBg:setPosition(slotBgSp:getContentSize().width/2,15)
                        slotBgSp:addChild(effectBg)

                        local effectLb = GetTTFLabelWrap(alienWeaponStoneVoApi:getStoneEffectById(stoneVo.id),20,CCSizeMake(effectBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        effectLb:setPosition(getCenterPoint(effectBg))
                        effectBg:addChild(effectLb)
                    else
                        local stoneColor = stoneColorCfg.color[k]
                        local slotUnLock,unLockLv = alienWeaponStoneVoApi:checkSlotUnLock(wID,stoneColor)
                        if slotUnLock==false then
                            local lockSp = CCSprite:createWithSpriteFrameName("new_lock_icon.png")
                            lockSp:setAnchorPoint(ccp(0.5,0.5))
                            lockSp:setPosition(slotBgSp:getContentSize().width/2,slotBgSp:getContentSize().height/2+8)
                            slotBgSp:addChild(lockSp)
                        else
                            local addSp = CCSprite:createWithSpriteFrameName("alien_stone_slot_add.png")
                            addSp:setAnchorPoint(ccp(0.5,0.5))
                            addSp:setPosition(slotBgSp:getContentSize().width/2,slotBgSp:getContentSize().height/2+8)
                            slotBgSp:addChild(addSp)

                            local fadeIn = CCFadeTo:create(1,100)
                            local fadeOut = CCFadeTo:create(1,255)
                            local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
                            local repeatForever=CCRepeatForever:create(seq)
                            addSp:runAction(repeatForever)
                        end
                    end
                end
            end

            local buffLevel = alienWeaponStoneVoApi:getStoneBuffLevel(wID)
            local isGrayFlag = false
            if buffLevel<1 then
                buffLevel = 1
                isGrayFlag = true
            end
            if buffLevel>3 then
                buffLevel = 3
            end
            local buffName = "alien_stone_buff_icon_"..buffLevel..".png"
            local function onBuffFunc()
                alienWeaponStoneVoApi:showStoneBuffSmallDialog(self.layerNum+1,self:getSelectWeaponIdx())
            end
            local buffItem = GetButtonItem6(buffName,onBuffFunc)
            buffItem:setPosition(ccp(60,centerBg:getContentSize().height+10))
            if isGrayFlag==true then
                buffItem:setColor(G_ColorGray)
            end

            local function onInfoFunc()
                local td=smallDialog:new()
                local tabStr = {" ",getlocal("aw_stone_equip_info_4"),getlocal("aw_stone_equip_info_3"),getlocal("aw_stone_equip_info_2"),getlocal("aw_stone_equip_info_1")," "}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
            local infoItem = GetButtonItem("ladder_help_btn.png","ladder_help_btn_down.png","ladder_help_btn_down.png",onInfoFunc)
            infoItem:setPosition(ccp(centerBg:getContentSize().width-60,centerBg:getContentSize().height+10))

            buffItem:setScale(infoItem:getContentSize().height/buffItem:getContentSize().height)

            local btnMenu = CCMenu:createWithItem(buffItem)
            btnMenu:addChild(infoItem)
            btnMenu:setPosition(ccp(0,0))
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
            centerBg:addChild(btnMenu)
        end
    end
end

-- 获取选中异星武器的位置
function alienWeaponStoneDialogTab1:getSelectWeaponIdx()
    return self.selectWeaponIdx
end

function alienWeaponStoneDialogTab1:dispose()
    eventDispatcher:removeEventListener("alienWeapon.stone.equip",self.refreshListener)
    
    self.iconTab = nil
    self.selectWeaponIdx = nil
    self.selectBorderSp = nil
    self.showWeaponBgTb = nil -- 所有武器的背景容器
    self.showEquipStoneBgTb = nil -- 所有武器宝石的背景容器
    self.oneKeyEquipTime = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.layerNum = nil
end


