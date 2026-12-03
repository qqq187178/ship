alienWeaponMainTab2={}

function alienWeaponMainTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.touchRect=nil
    
    self.touchEnable=nil
    self.touchArr=nil
    self.multTouch=nil
    self.isMoved=nil
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.lastTouchDownPoint=nil

    self.movedType=nil --0 原始 1 准备动  2正在动  3点在空白了

    self.showDetail = nil--是否显示详情
    self.posTab = nil
    self.iconTab = nil
    self.acTab = nil --正在翻动的tab

    self.viewSkillItem = nil--查看技能按钮（方便刷新按钮上面的文字显示）
    return nc
end

function alienWeaponMainTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    self.showDetail = false
    self.touchRect=CCRect(0,200,G_VisibleSizeWidth,G_VisibleSizeHeight-400)
    self.touchEnable=true
    self.touchArr={}
    self.multTouch=false
    self.isMoved=false

    self.movedType=0 --0 原始 1 准备动  2正在动  3点在空白了

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.bgLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.bgLayer:setTouchEnabled(true)

    local btnMenu = CCMenu:create()

    -- 查看技能信息
    local function viewSkill()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if self:checkIfClick() == false then
            do return end
        end
        if self.movedType == 1 or self.movedType == 2 then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)

        local btnLb = tolua.cast(self.viewSkillItem:getChildByTag(8),"CCLabelTTF")
        if self.showDetail == true then
            self.showDetail = false
            btnLb:setString(getlocal("alienWeapon_wear_viewSkill"))
        else
            self.showDetail = true
            btnLb:setString(getlocal("alienWeapon_wear_viewWeapon"))
        end
        for i=1,6 do
            local bgSp = self.iconTab[i]
            local wearWID =  alienWeaponVoApi:getWeaponWearForShow(i)
            if bgSp and wearWID and wearWID ~= 0 then
                local function onFlipHandler()
                    if bgSp then
                        bgSp:stopAllActions()
                        bgSp:removeAllChildrenWithCleanup(true)
                        bgSp:removeFromParentAndCleanup(true)
                        self.iconTab[i]=nil
                    end
                        
                    local bgSp2
                    if self.showDetail == true then
                        bgSp2=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg2.png")
                    else
                        bgSp2=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg.png")
                    end
                    bgSp2:setTag(i)
                    self.iconTab[i]=bgSp2
                    local card2Xx,card2yy = self.posTab[i]["x"],self.posTab[i]["y"]
                    bgSp2:setPosition(ccp(card2Xx,card2yy))
                    self.bgLayer:addChild(bgSp2,3)
                    if self.showDetail == true then
                        bgSp2:setFlipX(true)
                        self:addTouchSp(wearWID,bgSp2,true)
                    else
                        self:addTouchSp(wearWID,bgSp2)
                    end

                    local function onFlipHandler2()
                        bgSp2:stopAllActions()
                        self.acTab[i] = 0
                    end
                    local callFunc=CCCallFunc:create(onFlipHandler2)
                    
                    local acArr=CCArray:create()
                    if self.showDetail == true then
                        local orbitCamera=CCOrbitCamera:create(0.5,1,0,90,90,0,0)
                        acArr:addObject(orbitCamera)
                    else
                        local angleDiff=12
                        local angleDiffZ=90
                        -- if i==1 or i == 4 then
                        --     angleDiffZ=angleDiffZ+angleDiff
                        -- elseif k==2 then
                        -- elseif i==3 or i == 6 then
                        --     angleDiffZ=angleDiffZ-angleDiff
                        -- end
                        local orbitCamera2=CCOrbitCamera:create(0.5,1,0,0,angleDiffZ,0,0)
                        
                        local orbitCameraReverse2 = orbitCamera2:reverse()
                        acArr:addObject(orbitCameraReverse2)
                    end
                    acArr:addObject(callFunc)
                    local seq=CCSequence:create(acArr)
                    bgSp2:runAction(seq)
                end
                local callFunc=CCCallFunc:create(onFlipHandler)
                local delay=CCDelayTime:create(2)
                

                local acArr=CCArray:create()
                if self.showDetail == true then
                    --旋转的时间，起始半径，半径差，起始z角，旋转z角差，起始x角，旋转x角差
                    local angleDiff=12
                    local angleDiffZ=90
                    -- if i==1 or i == 4 then
                    --     angleDiffZ=angleDiffZ+angleDiff
                    -- elseif i==2 then
                    -- elseif i==3 or i == 6 then
                    --     angleDiffZ=angleDiffZ-angleDiff
                    -- end
                    local orbitCamera=CCOrbitCamera:create(0.5,1,0,0,angleDiffZ,0,0)
                    acArr:addObject(orbitCamera)
                else
                    --旋转的时间，起始半径，半径差，起始z角，旋转z角差，起始x角，旋转x角差
                    local orbitCamera2=CCOrbitCamera:create(0.5,1,0,90,90,0,0)
                    local orbitCameraReverse2 = orbitCamera2:reverse()
                    acArr:addObject(orbitCameraReverse2)
                end

                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                bgSp:runAction(seq)
                self.acTab[i] = 1
            end
        end
    end
    self.viewSkillItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",viewSkill,nil,getlocal("alienWeapon_wear_viewSkill"),G_t8,8)
    btnMenu:addChild(self.viewSkillItem)

    --最大战力
    local function touchBestFight()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self:checkIfClick() == false then
            do return end
        end
        if self.movedType == 1 or self.movedType == 2 then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        -- 获取最大战力
        local maxTb=alienWeaponVoApi:getBestWeapons()
        
        for i=1,6 do
            self:touchTackOff(i)
        end
        
        local index = 1
        for k,v in pairs(maxTb) do
            alienWeaponVoApi:wearWeapon(index,v.id)
            self:updatePosition(index,v.id)
            index = index + 1   
        end
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==18)then
            otherGuideMgr:toNextStep()
        end
    end
    local bestItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",touchBestFight,nil,getlocal("autoMaxPower"),G_t8)
    btnMenu:addChild(bestItem)


    local function saveClick()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self:checkIfClick() == false then
            do return end
        end
        if self.movedType == 1 or self.movedType == 2 then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        local request = alienWeaponVoApi:checkIfWearChanged()
        if request == true then
            local function onConfirm()
                local function updateWearCallBack()
                    if self.parent and self.parent.refresh then
                        self.parent:refresh(2)
                    end
                end
                alienWeaponVoApi:updateWear(updateWearCallBack)
            end
            local function onCancel()
                alienWeaponVoApi:resetWear()
                self:refresh()
            end
            local promptStr = getlocal("alienWeapon_saveWearSure")
            if alienWeaponStoneVoApi:checkFuncOpen()==true then
                promptStr = promptStr.. "\n" .. getlocal("aw_stone_takeOff_prompt")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1,nil,nil,onCancel)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_notWearChanged"),30)
        end
    end
    local saveItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",saveClick,nil,getlocal("collect_border_save"),G_t8)
    btnMenu:addChild(saveItem)

    btnMenu:alignItemsHorizontallyWithPadding(40)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu)
    btnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2, 80))


    local weaponDesc = GetTTFLabelWrap(getlocal("alienWeapon_mainTab2Desc"),G_t15,CCSizeMake(self.bgLayer:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    weaponDesc:setPosition(ccp(self.bgLayer:getContentSize().width/2,160))
    self.bgLayer:addChild(weaponDesc)
    
    self.posTab = {}
    self.iconTab = {}
    self.acTab = {0,0,0,0,0,0}
    self:showWearWeapons()

    return self.bgLayer
end

function alienWeaponMainTab2:checkIfClick()
    if self.acTab then
        for k,v in pairs(self.acTab) do
            if v == 1 then
                return false
            end
        end
    end
    return true
end

function alienWeaponMainTab2:showWearWeapons()
    local tankX = 0
    -- 排列按钮
    for i=0,1 do
        if i==0 then
            tankX = self.bgLayer:getContentSize().width/2 + 150
        elseif i==1 then
            tankX = self.bgLayer:getContentSize().width/2 - 150
        end

        for j=0,2 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(self.bgLayer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                -- 有舰队或者将领才显示
                bgSp=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg.png")
                bgSp:setTag(tag)
                
                local tankY = 98
                local yOff = 35
                
                bgSp:setPosition(tankX,self.bgLayer:getContentSize().height-300-bgSp:getContentSize().height*j-yOff*j)
                self.bgLayer:addChild(bgSp,3)

                local bgSp1 = CCSprite:createWithSpriteFrameName("alienWeapon_wearBg.png")
                bgSp1:setPosition(bgSp:getPositionX(),bgSp:getPositionY())
                self.bgLayer:addChild(bgSp1,1)

                -- 舰队为空时显示
                local nullTankSp = CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                nullTankSp:setAnchorPoint(ccp(0.5,0.5))
                nullTankSp:setPosition(ccp(bgSp1:getContentSize().width/2,(bgSp1:getContentSize().height - 32)/2))
                bgSp1:addChild(nullTankSp,1)


                local queueNum=CCSprite:createWithSpriteFrameName("troops_pos_"..tag..".png")
                queueNum:setAnchorPoint(ccp(1,0))
                queueNum:setPosition(ccp(bgSp1:getContentSize().width-8,8))   --(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                bgSp1:addChild(queueNum,1)

                local gsize = 20

                -- 头顶显示文字(无)
                local headNameLb=GetTTFLabel(getlocal("fight_content_null"),G_t11)
                headNameLb:setAnchorPoint(ccp(0.5,0.5))
                headNameLb:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height-16))
                bgSp1:addChild(headNameLb,3)

                self.posTab[tag] = ccp(bgSp:getPositionX(),bgSp:getPositionY())
                self.iconTab[tag] = bgSp

                local bgSp2 = CCSprite:createWithSpriteFrameName("alienWeapon_wearNoBg.png")
                bgSp2:setPosition(bgSp:getPositionX(),bgSp:getPositionY())
                self.bgLayer:addChild(bgSp2,2)
                bgSp2:setTag(22+tag)
            end

            bgSp:setOpacity(0)

            -- 移除掉之前add的touchSp,准备添加新的舰队或将领
            if bgSp:getChildByTag(2) then
                local sp2=bgSp:getChildByTag(2)
                if sp2 then
                    sp2:removeFromParentAndCleanup(true)
                end
            end
            --该位置装配的武器ID
            local wearWID =  alienWeaponVoApi:getWeaponWearForShow(tag)

            local moveStay = tolua.cast(self.bgLayer:getChildByTag(22+tag),"CCSprite")
            if wearWID and wearWID ~= 0 then
                self:addTouchSp(wearWID,bgSp)
                moveStay:setVisible(true)
            else
                moveStay:setVisible(false)
            end
        end
    end
end

function alienWeaponMainTab2:addTouchSp(wID,parent,flip)
    local awmSize=G_t11
    if G_isLongLanguage() then
        awmSize=16
    end
    local wVo = alienWeaponVoApi:getWeaponVoById(wID)
    if wVo == nil then
        do return end
    end
    local addLayer=CCLayer:create()
    parent:addChild(addLayer)
    addLayer:setTag(2)

    -- 显示背景
    parent:setOpacity(255)
    local lvLb = GetTTFLabel(G_LV()..wVo.lv,awmSize)
    addLayer:addChild(lvLb)
    if flip == true then
        lvLb:setFlipX(true)
    end

    local weaponName = GetTTFLabelWrap(alienWeaponVoApi:getWeaponName(wID,wVo.sLv),awmSize,CCSizeMake(170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    addLayer:addChild(weaponName)
    weaponName:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(nil,wID))
    if flip == true then
        weaponName:setFlipX(true)
    end
    
    local wCfg = alienWeaponVoApi:getWeaponCfgById(wID)
    if self.showDetail == true then
        if flip == true then
            lvLb:setAnchorPoint(ccp(0,0.5))
            lvLb:setPosition(ccp(parent:getContentSize().width-50,parent:getContentSize().height-16))

            weaponName:setAnchorPoint(ccp(1,0.5))
            weaponName:setPosition(ccp(parent:getContentSize().width-60,parent:getContentSize().height-16))
        else
            lvLb:setAnchorPoint(ccp(1,0.5))
            lvLb:setPosition(ccp(75,parent:getContentSize().height-16))

            weaponName:setAnchorPoint(ccp(0,0.5))
            weaponName:setPosition(ccp(80,parent:getContentSize().height-16))
        end

        local line = CCSprite:createWithSpriteFrameName("alienWeapon_wearLine.png")
        line:setAnchorPoint(ccp(0.5,0.5))
        line:setScale((parent:getContentSize().width - 20)/line:getContentSize().width)
        line:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height-32))
        addLayer:addChild(line)

        
        if wCfg.skill then
            local skillNameStr = alienWeaponVoApi:getWeaponSkillName(wCfg.skill,wVo.sLv)
            local skillName = GetTTFLabelWrap(skillNameStr,awmSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            addLayer:addChild(skillName)
            skillName:setColor(G_ColorBlue)

            local skillDesc = alienWeaponVoApi:getWeaponSkillDesc(wCfg.skill,wVo.sLv)
            local showSkillDesc = G_getPointStr(skillDesc,200 * 3,20)
            local skillDescLb = GetTTFLabelWrap(showSkillDesc,awmSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            addLayer:addChild(skillDescLb)
            if flip == true then
                skillName:setFlipX(true)
                skillDescLb:setFlipX(true)

                skillName:setAnchorPoint(ccp(1,1))
                skillName:setPosition(ccp(parent:getContentSize().width - 20,parent:getContentSize().height - 42))

                skillDescLb:setAnchorPoint(ccp(1,1))
                skillDescLb:setPosition(ccp(parent:getContentSize().width - 20,skillName:getPositionY() - skillName:getContentSize().height - 10))
            else
                skillName:setAnchorPoint(ccp(0,1))
                skillName:setPosition(ccp(20,parent:getContentSize().height - 42))

                skillDescLb:setAnchorPoint(ccp(0,1))
                skillDescLb:setPosition(ccp(20,skillName:getPositionY() - skillName:getContentSize().height - 10))
            end
        else
            local noSkillLb = GetTTFLabelWrap(getlocal("alienWeapon_wear_noSkill"),awmSize,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            noSkillLb:setAnchorPoint(ccp(0.5,0.5))
            noSkillLb:setPosition(ccp(parent:getContentSize().width/2,(parent:getContentSize().height - 32)/2))
            addLayer:addChild(noSkillLb)
            if flip == true then
                noSkillLb:setFlipX(true)
            end
        end
    else
        local strongLb=GetTTFLabel(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(wID)}),awmSize)
        strongLb:setAnchorPoint(ccp(0.5,0.5))
        strongLb:setPosition(ccp(parent:getContentSize().width/2,parent:getContentSize().height-16))
        addLayer:addChild(strongLb,3)
        if flip == true then
            strongLb:setFlipX(true)
        end

        --武器图片
        local touchSp=CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponIconBg(wCfg.color))
        touchSp:setScale(80/touchSp:getContentSize().width)
        addLayer:addChild(touchSp)

        local awSp= CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(wID))
        if awSp == nil then
            awSp = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
        end
        awSp:setAnchorPoint(ccp(0.5,0.5))
        awSp:setPosition(getCenterPoint(touchSp))
        awSp:setScale(0.4)
        touchSp:addChild(awSp)

        if flip == true then
            touchSp:setPosition(ccp(parent:getContentSize().width - 50,(parent:getContentSize().height - 32)/2))

            lvLb:setAnchorPoint(ccp(1,0))
            lvLb:setPosition(ccp(parent:getContentSize().width - 100,touchSp:getPositionY()-40))
            
            weaponName:setAnchorPoint(ccp(1,1))
            weaponName:setPosition(ccp(parent:getContentSize().width - 100,touchSp:getPositionY()+40))
        else
            touchSp:setPosition(ccp(50,(parent:getContentSize().height - 32)/2))

            lvLb:setAnchorPoint(ccp(0,0))
            lvLb:setPosition(ccp(100,touchSp:getPositionY()-40))
            
            weaponName:setAnchorPoint(ccp(0,1))
            weaponName:setPosition(ccp(100,touchSp:getPositionY()+40))
        end    

        alienWeaponStoneVoApi:addStoneIconOnWeapon(touchSp,wID,2)      
    end
    local spDelect=CCSprite:createWithSpriteFrameName("IconFault.png")
    
    -- spDelect:setScale(0.7)
    if flip == true then
        spDelect:setAnchorPoint(ccp(0,0))
        spDelect:setPosition(ccp(5,5))
    else
        spDelect:setAnchorPoint(ccp(1,0))
        spDelect:setPosition(ccp(parent:getContentSize().width-5,5))
    end
    addLayer:addChild(spDelect,5)
end

function alienWeaponMainTab2:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0


    if isMoveEnd==true then
        for i=1,6 do


            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-100,tPos.y-tempIcon:getContentSize().height/2,200,tempIcon:getContentSize().height)

            if tRect:containsPoint(ccp(x,y))==true then

                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end

                return tempIcon,i,isTouchedSoldier


            end
        end
    else
        for i=1,6 do

            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]        
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)

            if tRect:containsPoint(ccp(x,y))==true then

                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end

                return tempIcon,i,isTouchedSoldier
            end
        end
    end

    return tIcon,idx
end

function alienWeaponMainTab2:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            self.movedType=2
            self.touchedIcon:setScale(1.15)
            self.bgLayer:reorderChild(self.touchedIcon,8)
        end
    end
end

function alienWeaponMainTab2:shakeIt(icon)

    local scaleToBig =  CCScaleTo:create(0.1,1.05)
    local scaleToNormal =  CCScaleTo:create(0.1,1)

    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)

    local seq=CCSequence:create(acArr)
    icon:stopAllActions()
    icon:runAction(seq)

end 

function alienWeaponMainTab2:touchConfig(tId)

    if self.iconTab[tId]:getChildByTag(2) then
        self:touchTackOff(tId,true)
    else
        self:touchBlank(tId)
    end
end

--点击脱掉装配
function alienWeaponMainTab2:touchTackOff(tag,isClick)
    if isClick then
        PlayEffect(audioCfg.mouseClick)
    end
    
    alienWeaponVoApi:takeOffWeapon(tag)

    local parent = self.iconTab[tag]
    if parent then
        parent:stopAllActions()
        parent:setOpacity(0)
        local spA=parent:getChildByTag(2)
        if spA then
            spA:removeFromParentAndCleanup(true)
            spA = nil
        end
    end
    self:updateMoveStay(tag)
end


function alienWeaponMainTab2:touchBlank(tag)
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    if self:checkIfClick() == false then
        do return end
    end
    local function callBack(wID)
        alienWeaponVoApi:wearWeapon(tag,wID)
        self:updatePosition(tag)
    end
    require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponSelectDialog"
    alienWeaponSelectDialog:showSelectWeaponDialog(self.layerNum+1,callBack)
    PlayEffect(audioCfg.mouseClick)
end

function alienWeaponMainTab2:touchEvent(fn,x,y,touch)
    -- print("touchEvent",fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        if self.bgLayer:isVisible()==false then
            return 0
        end

        if self:checkIfClick() == false then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        if tIcon==nil or tId==0 then
            return 0
        end
        self.touchedIcon=tIcon
        self.touchedId=tId

        if isTouchedSoldier==true then
            local function startMove()
                self:beginSwitch()
            end
            local callFuncS = CCCallFunc:create(startMove)
            local delayAction=CCDelayTime:create(1.0)
            local seq=CCSequence:createWithTwoActions(delayAction,callFuncS)
            self.touchedIcon:runAction(seq)
            self.movedType=1

        else
            self.movedType=3
        end

        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false or self.movedType==3 then
             do
                return
             end
        end
        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸

            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if G_isIOS()==false then
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                    self.isMoved=false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<30 then
                    self.isMoved=false
                    do return end
                end
            end
            if self.movedType==1 then
                self.touchedIcon:stopAllActions()
                self.movedType=2
                self.touchedIcon:setScale(1.2)
                self.bgLayer:reorderChild(self.touchedIcon,8)
            end

            if self.movedType==2 then
                self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
                local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))
                self.touchedIcon:setPosition(tmpPos)
                self.firstOldPos=curPos
                self.isMoving=true

                -- 移动到的
                local tIcon,tId,isTouchedSoldier  = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)
                if tId~=self.movedId and self.movedIcon then
                    self.movedIcon=nil
                    self.movedId=0
                end

                if tIcon~=nil and tId~=0 and isTouchedSoldier and tId~=self.movedId and tId~=self.touchedId then
                    self.movedIcon=tIcon
                    self.movedId=tId
                end
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
             do
                return
             end
        end
        if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false
            if self.touchedIcon and self.touchedId then
                local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)

                local iconPos = nil

                if tIcon~=nil and tId~=0 and tId~=self.touchedId then

                    tIcon:setPosition(self.posTab[self.touchedId])
                    self:shakeIt(tIcon)
                    self.iconTab[self.touchedId]=tIcon
                    self.iconTab[tId]=self.touchedIcon

                    tIcon:setTag(self.touchedId)
                    self.touchedIcon:setTag(tId)

                    iconPos=self.posTab[tId]

                    alienWeaponVoApi:exchangeWeapons(self.touchedId,tId)
                    
                    --交换位置后刷新每项的标题显示
                    self:updateMoveStay(self.touchedId)
                    self:updateMoveStay(tId)
                end

                if iconPos  then
                    self.touchedIcon:setPosition(iconPos)
                    self:shakeIt(self.touchedIcon) 
                else 
                    self.touchedIcon:setPosition(self.posTab[self.touchedId])
                end
                self.touchedIcon:setScale(1)
                self.bgLayer:reorderChild(self.touchedIcon,5)
            end
        else
            if self.touchedIcon~=nil then
                self.touchedIcon:stopAllActions()
                if self.touchedId~=0 then
                    if self.movedType==2 then
                        self.touchedIcon:setScale(1)
                        self.parentLayer:reorderChild(self.touchedIcon,5)
                    elseif (self.movedType==1 or self.movedType==3) then
                        self:touchConfig(self.touchedId)
                    end
                end   
            end
            
        end
        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0

        self.movedIcon=nil
        self.movedId=0
        
        self.touchArr={}
    else
        if self.touchedIcon then
            self.touchedIcon:stopAllActions()
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            self.touchedIcon:setScale(1)
            self.parentLayer:reorderChild(self.touchedIcon,5)
        end 
        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0

        self.movedIcon=nil
        self.movedId=0
        
        self.touchArr={} 
    end  
end

function alienWeaponMainTab2:updateMoveStay(position)
    local moveStay = tolua.cast(self.bgLayer:getChildByTag(22+position),"CCSprite")
    local wearWID = alienWeaponVoApi:getWeaponWearForShow(position)
    if wearWID ~= 0 then
        moveStay:setVisible(true)
    else
        moveStay:setVisible(false)
    end
end


function alienWeaponMainTab2:refresh()
    for i=1,6 do
        self:updatePosition(i)
    end
end

function alienWeaponMainTab2:updatePosition(posIndex,wearWID)
    local sp=self.iconTab[posIndex]
    if sp then
        sp:stopAllActions()
        sp:removeAllChildrenWithCleanup(true)
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    --注意：这里直接删除并重新添加是因为翻动之后当前的显示顺序发生了变化，不统一，直接执行
    -- addTouchSp(v.id,sp)的话会出现顺序错乱的情况
    local bgSp2
    if self.showDetail == true then
        bgSp2=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg2.png")
    else
        bgSp2=CCSprite:createWithSpriteFrameName("alienWeapon_wearBg.png")
    end
    bgSp2:setTag(posIndex)
    self.iconTab[posIndex]=bgSp2
    local card2Xx,card2yy = self.posTab[posIndex]["x"],self.posTab[posIndex]["y"]
    bgSp2:setPosition(ccp(card2Xx,card2yy))
    self.bgLayer:addChild(bgSp2,3)
    bgSp2:setOpacity(0)
    
    if wearWID == nil then
        wearWID =  alienWeaponVoApi:getWeaponWearForShow(posIndex)
    end
    if wearWID and wearWID ~= 0 then
        self:addTouchSp(wearWID,bgSp2) 
    end
    self:updateMoveStay(posIndex)
end

function alienWeaponMainTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.touchRect=nil
    
    self.touchEnable=nil
    self.touchArr=nil
    self.multTouch=nil
    self.isMoved=nil
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.lastTouchDownPoint=nil

    self.movedType=nil --0 原始 1 准备动  2正在动  3点在空白了

    self.showDetail = nil--是否显示详情
    self.posTab = nil
    self.iconTab = nil
    self.acTab = nil --正在翻动的tab

    self.viewSkillItem = nil--查看技能按钮（方便刷新按钮上面的文字显示）
end



