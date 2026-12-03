alienWeaponUpgradeTab2={}

function alienWeaponUpgradeTab2:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.weaponID = wID
    self.lvLb = nil
    self.strongLb = nil
    self.strongArrow = nil
    self.nextStrongLb = nil

    self.attInfoLayer = nil
    self.skillName = nil
    self.skillName2 = nil

    self.mvTb = nil
    self.actionSp = nil

    self.advanceBtn = nil
    self.costBg = nil
    self.rewardPosTb = nil
    self.rewardIconTb = nil
    self.maxLb = nil


    self.tv = nil
    self.isAction = nil --是否正在播放强化动画
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_1.plist")

    return nc
end

function alienWeaponUpgradeTab2:init(layerNum,parent,topStartY, topHeight, rightStartX)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
    if weaponVo then 
        local startY = topStartY - topHeight/2

        self.lvLb = GetTTFLabel(G_LV()..weaponVo.lv,G_t11)
        self.lvLb:setAnchorPoint(ccp(0,0))
        self.lvLb:setPosition(ccp(rightStartX,startY + 10))
        self.bgLayer:addChild(self.lvLb)

        startY =  startY - 40

        --装备强度
        self.strongLb = GetTTFLabel(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.weaponID)}),G_t11)
        self.strongLb:setAnchorPoint(ccp(0,0.5))
        self.strongLb:setPosition(ccp(rightStartX, startY+10 + self.strongLb:getContentSize().height/2))
        self.bgLayer:addChild(self.strongLb)

        self.strongArrow = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
        self.strongArrow:setAnchorPoint(ccp(0,0.5))
        self.strongArrow:setPosition(ccp(rightStartX + self.strongLb:getContentSize().width+3,self.strongLb:getPositionY()))
        self.bgLayer:addChild(self.strongArrow)

        self.nextStrongLb = GetTTFLabel(alienWeaponVoApi:getWeaponStrong(self.weaponID,nil,nil,true),G_t11)
        self.nextStrongLb:setAnchorPoint(ccp(0,0.5))
        self.nextStrongLb:setPosition(ccp(self.strongArrow:getPositionX() + self.strongArrow:getContentSize().width+3, self.strongLb:getPositionY()))
        self.bgLayer:addChild(self.nextStrongLb)

        local maxLv,limitType=alienWeaponVoApi:weaponAdvanceMaxLv(self.weaponID)
        if tonumber(weaponVo.sLv)<tonumber(maxLv) then
            self.strongArrow:setVisible(true)
            self.nextStrongLb:setVisible(true)
        else
            self.strongArrow:setVisible(false)
            self.nextStrongLb:setVisible(false)
        end

        local function nilFunc(hd,fn,idx)
        end
        self.attInfoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",CCRect(20, 20, 10, 10),nilFunc)
        self.attInfoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, topStartY - topHeight - 290))
        self.attInfoLayer:ignoreAnchorPointForPosition(false)
        self.attInfoLayer:setTouchPriority(-(self.layerNum-1)*20-1)
        self.attInfoLayer:setAnchorPoint(ccp(0,0))
        self.attInfoLayer:setPosition(ccp(30,280))
        self.bgLayer:addChild(self.attInfoLayer)

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.attInfoLayer:getContentSize().width,self.attInfoLayer:getContentSize().height - 80),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setAnchorPoint(ccp(0,0))
        self.tv:setPosition(ccp(0,74))
        self.attInfoLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(120)  

        self:showContent(weaponVo)      
    end
    return self.bgLayer
end


function alienWeaponUpgradeTab2:showContent(weaponVo)
    local lbW = self.bgLayer:getContentSize().width/2

    -- 已经升到顶级
    self.maxLb=GetTTFLabelWrap(getlocal("alienWeapon_advanceMaxLv"),G_t11,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.maxLb:setAnchorPoint(ccp(0.5,0))
    self.maxLb:setPosition(lbW,120)
    self.bgLayer:addChild(self.maxLb,1)
    self.maxLb:setColor(G_ColorRed)
    
    local awuSize=25
    if G_isLongLanguage() then
        awuSize=18
    end
    local weaponCfg = alienWeaponVoApi:getWeaponCfgById(self.weaponID)
    local maxLv,limitType=alienWeaponVoApi:weaponAdvanceMaxLv(self.weaponID)
    if tonumber(weaponVo.sLv)<tonumber(maxLv) then
        self.maxLb:setVisible(false)
        if weaponCfg.skill then
            self:addMvTb()
            self.skillName = GetTTFLabel(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv),G_t11)
            self.skillName:setAnchorPoint(ccp(0.5,0.5))
            self.skillName:setPosition(ccp(self.attInfoLayer:getContentSize().width * 0.25, 38))
            self.attInfoLayer:addChild(self.skillName)
            
            self.skillName2 = GetTTFLabel(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv+1),G_t13)
            self.skillName2:setAnchorPoint(ccp(0.5,0.5))
            self.skillName2:setPosition(ccp(self.attInfoLayer:getContentSize().width * 0.75, 38))
            self.attInfoLayer:addChild(self.skillName2)
            -- self.skillName2:setColor(G_ColorGreenLine)
        else
            self.skillName = GetTTFLabel(getlocal("alienWeapon_wear_noSkill"),G_t11)
            self.skillName:setAnchorPoint(ccp(0.5,0.5))
            self.skillName:setPosition(ccp(self.attInfoLayer:getContentSize().width/2, 38))
            self.attInfoLayer:addChild(self.skillName)
            self.skillName:setColor(G_ColorRed)
        end

        local function gotoAdvance()
            local weapon = alienWeaponVoApi:getWeaponVoById(self.weaponID)
            local canAdvance,limitType = alienWeaponVoApi:checkIfCanAdvance(self.weaponID,weapon.sLv)
            if canAdvance == true then
               self:sureGotoAdvance()
            else
                local tipStr
                if limitType == 1 then
                    tipStr=getlocal("backstage12026")
                elseif limitType == 2 then
                    tipStr=getlocal("alienWeapon_upgradeMaxLv1",{alienWeaponVoApi:getAdvanceNeedLv(weapon.sLv+1)})
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            end
        end
        local advanceItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",gotoAdvance,8,getlocal("upgrade"),25)
        advanceItem:setAnchorPoint(ccp(0.5,0))
        self.advanceBtn=CCMenu:createWithItem(advanceItem);
        self.advanceBtn:setTouchPriority(-(self.layerNum-1)*20-4);
        self.advanceBtn:setPosition(ccp(lbW,30))
        self.bgLayer:addChild(self.advanceBtn)

        local function nilFunc(hd,fn,idx)
        end

        self.costBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
        self.costBg:setAnchorPoint(ccp(0.5,1))
        self.costBg:setPosition(ccp(lbW,270))
        self.bgLayer:addChild(self.costBg)

        local costTitle=GetTTFLabel(getlocal("alienWeapon_advanceCost"),G_t11)
        costTitle:setColor(G_ColorYellowPro)
        costTitle:setPosition(getCenterPoint(self.costBg))
        self.costBg:addChild(costTitle)

        self.rewardPosTb = {}
        self.rewardIconTb = {}
        local advanceCost,advanceCostNum = alienWeaponVoApi:getAdvanceCost(self.weaponID,weaponVo.sLv)
        advanceCost=FormatItem(advanceCost,nil,true) 
        local rLen = SizeOfTable(advanceCost)

        local rewardSize = 90
        local jiange = 30
        local totalWidth = rLen * rewardSize + (rLen - 1) * jiange
        local startX = (self.bgLayer:getContentSize().width - totalWidth)/2 + rewardSize/2

        for i=1,SizeOfTable(advanceCost) do
            local item = advanceCost[i]
            local costNum = advanceCostNum[item.key]

            self.rewardPosTb[i] = {startX + (i-1) * (rewardSize + jiange),160}
            
            local addDescStr = nil
            if item.key and type(item.key)=="string" then
                local headStr = string.sub(item.key,1,2)
                if headStr=="af" then
                    addDescStr = getlocal("alienWeapon_af_come_from")
                elseif headStr=="ap" then
                    local strId = string.sub(item.key,3,string.len(item.key))
                    if tonumber(strId)<5 then
                        addDescStr = getlocal("alienWeapon_ap_come_from_1")
                    else
                        addDescStr = getlocal("alienWeapon_ap_come_from_5")
                    end
                end
            end
            local rewardIcon=G_getItemIcon(item,rewardSize,true,self.layerNum+1,nil,nil,addDescStr,nil,nil,nil,100)
            rewardIcon:setTouchPriority(-(self.layerNum-1)*20-3)
            rewardIcon:setPosition(ccp(self.rewardPosTb[i][1],self.rewardPosTb[i][2]))
            self.bgLayer:addChild(rewardIcon)
            
            
            local numLb = GetTTFLabel(getlocal("scheduleChapter",{FormatNumber(item.num),costNum}),G_t11)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(rewardIcon:getPositionX() + 45,115)
            self.bgLayer:addChild(numLb)
            if item.num < costNum then
                numLb:setColor(G_ColorRed)
                rewardIcon:setColor(G_ColorGray)
            else
                numLb:setColor(G_ColorGreenLine)
            end
            self.rewardIconTb[item.key] = {rewardIcon,numLb,item}
        end 
    else
        if weaponCfg.skill then
            self.skillName = GetTTFLabel(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv),G_t11)
            self.skillName:setAnchorPoint(ccp(0.5,0.5))
            self.skillName:setPosition(ccp(self.attInfoLayer:getContentSize().width * 0.5, 38))
            self.attInfoLayer:addChild(self.skillName)
        end
        self.maxLb:setVisible(true)
    end
end

function alienWeaponUpgradeTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(self.weaponID)
        if weaponAttUpCfg then
            return math.ceil(SizeOfTable(weaponAttUpCfg)/2)
        end
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgLayer:getContentSize().width-60,80)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-60
        local cellHeight = 80
        local weaponAttUpCfg = alienWeaponVoApi:getWeaponAttUpCfgById(self.weaponID,true)
        if weaponAttUpCfg then
            local attIndex,attCfg
            for k=1,2 do
                attIndex = idx * 2 + k
                attCfg = weaponAttUpCfg[attIndex]
                if attCfg then
                    -- 描述文字
                    local detailStr = getlocal(attCfg[4])

                    -- 属性图标
                    local function iconClick()
                    end
                    local attackSp = LuaCCSprite:createWithSpriteFrameName(attCfg[3],iconClick)
                    local iconScale= 50/attackSp:getContentSize().width
                    attackSp:setAnchorPoint(ccp(0,0.5))
                    attackSp:setPosition(ccp(20 + (cellWidth - 40)/2 * (k-1),cellHeight/2))
                    attackSp:setScale(iconScale)
                    attackSp:setTouchPriority(-(self.layerNum-1)*20-4)
                    cell:addChild(attackSp)

                    -- 加成文字  GetTTFLabelWrap
                    local detailLb=GetTTFLabel(detailStr,G_t4)
                    detailLb:setAnchorPoint(ccp(0,0))
                    detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2+4))
                    cell:addChild(detailLb)

                    local addValue = alienWeaponVoApi:getAttValueByType(self.weaponID,attCfg[1])
                    local attLb
                    if attCfg[1] == "arp" or attCfg[1] == "armor" then
                        attLb=GetTTFLabel("+"..addValue,G_t11)
                    else
                        attLb=GetTTFLabel("+"..(addValue * 100).."%",G_t11)
                    end
                    attLb:setAnchorPoint(ccp(0,1))
                    attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2-4))
                    cell:addChild(attLb)

                    local nextAddValue = alienWeaponVoApi:getAttValueByTypeNextSLv(self.weaponID,attCfg[1])
                    if nextAddValue then
                        local startX = attLb:getPositionX() + attLb:getContentSize().width+3
                        local startY = attLb:getPositionY() - attLb:getContentSize().height/2
                        local aIcon = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
                        aIcon:setAnchorPoint(ccp(0,0.5))
                        aIcon:setPosition(ccp(startX,startY))
                        cell:addChild(aIcon)

                        startX = startX + aIcon:getContentSize().width + 3
                        local nextAttLb
                        if attCfg[1] == "arp" or attCfg[1] == "armor" then
                            nextAttLb=GetTTFLabel("+"..nextAddValue,G_t13)
                        else
                            nextAttLb=GetTTFLabel("+"..(nextAddValue * 100).."%",G_t13)
                        end
                        nextAttLb:setAnchorPoint(ccp(0,0.5))
                        nextAttLb:setPosition(ccp(startX,startY))
                        cell:addChild(nextAttLb)
                        nextAttLb:setColor(G_ColorGreenLine)
                    end
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
             return 0
        else
             return 1
        end
    end
end

function alienWeaponUpgradeTab2:sureGotoAdvance()
    if self.isAction == true then
        do
            return
        end
    end
    local function playAction2()
        local pzFrameName="alienWeaponadvance_1.png" --碰撞动画
        local advacneSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,8 do
            local nameStr="alienWeaponadvance_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        advacneSp:setAnchorPoint(ccp(0.5,0.5))
        advacneSp:setScale(2.0)
        advacneSp:setPosition(ccp(self.lvLb:getPositionX() - 110,self.lvLb:getPositionY()))
        self.bgLayer:addChild(advacneSp,99)

        local function removeSp()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_advance_success"),30)
            advacneSp:removeFromParentAndCleanup(true)
            self.isAction = nil
        end
        local  animEnd=CCCallFuncN:create(removeSp)
        local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
        advacneSp:runAction(pzSeq)
    end
    local function playAction()
        self.isAction = true
        local len = SizeOfTable(self.rewardPosTb)
        for i=1,len do
            local pSp = CCParticleSystemQuad:create("public/alienWeapon/alienWeaponadvancelight.plist")--"public/rewardcenter1.plist")--
            pSp:setPositionType(kCCPositionTypeFree)
            pSp:setPosition(ccp(self.rewardPosTb[i][1],self.rewardPosTb[i][2]))
            pSp:setTag(20 + i)
            self.bgLayer:addChild(pSp,99)
            
            local scaleTo=CCScaleTo:create(0.2,1.2)
            local scaleTo1=CCScaleTo:create(0.2,1)

            local moveTo=CCMoveTo:create(1.5,CCPointMake(self.lvLb:getPositionX() - 110,self.lvLb:getPositionY()))
                -- 创建正弦缓冲动作  
            local moveEase = CCEaseSineIn:create(moveTo)--CCEaseSineInOut  CCEaseElasticIn
            local function removeSp()
                if tolua.cast(self.bgLayer:getChildByTag(20 + len),"CCSprite") == pSp then
                    playAction2()
                end
                pSp:removeFromParentAndCleanup(true)
                pSp = nil
            end
            local  animEnd=CCCallFuncN:create(removeSp)
            local acArr = CCArray:create()
            acArr:addObject(scaleTo)
            acArr:addObject(scaleTo1)
            acArr:addObject(moveEase)
            acArr:addObject(animEnd)
            local  seq=CCSequence:create(acArr)
            pSp:runAction(seq)
        end 
    end
    alienWeaponVoApi:weaponAdvance(self.weaponID,playAction)
end

function alienWeaponUpgradeTab2:refresh()
    if self then
        local weaponVo = alienWeaponVoApi:getWeaponVoById(self.weaponID)
        if weaponVo then
            if self.lvLb then
                self.lvLb:setString(G_LV()..weaponVo.lv)
            end
            if self.strongLb then
                self.strongLb:setString(getlocal("superEquip_infoStrong",{alienWeaponVoApi:getWeaponStrong(self.weaponID)}))
            end
        end
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        local weaponCfg = alienWeaponVoApi:getWeaponCfgById(self.weaponID)
        local maxLv,limitType=alienWeaponVoApi:weaponAdvanceMaxLv(self.weaponID)
        if tonumber(weaponVo.sLv)<tonumber(maxLv) then
            self.strongArrow:setPosition(ccp(self.strongLb:getPositionX() + self.strongLb:getContentSize().width + 3, self.strongLb:getPositionY()))
            self.nextStrongLb:setString(alienWeaponVoApi:getWeaponStrong(self.weaponID,nil,nil,true))
            self.nextStrongLb:setPosition(ccp(self.strongArrow:getPositionX() + self.strongArrow:getContentSize().width + 3, self.strongArrow:getPositionY()))
            self.strongArrow:setVisible(true)
            self.nextStrongLb:setVisible(true)

            self.maxLb:setVisible(false)
            
            if weaponCfg.skill then
                if self.skillName then
                    self.skillName:setString(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv))
                end
                if self.skillName2 then
                    self.skillName2:setString(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv+1))
                end
            end

            local advanceCost,advanceCostNum = alienWeaponVoApi:getAdvanceCost(self.weaponID,weaponVo.sLv)
            if advanceCost then
                advanceCost=FormatItem(advanceCost,nil,true) 
                for k,v in pairs(advanceCost) do
                    if self.rewardIconTb[v.key] then
                        local numLb = tolua.cast(self.rewardIconTb[v.key][2],"CCLabelTTF")
                        local rewardIcon = tolua.cast(self.rewardIconTb[v.key][1],"CCSprite")
                        if numLb and rewardIcon then
                            local costNum = advanceCostNum[v.key]
                            numLb:setString(getlocal("scheduleChapter",{FormatNumber(v.num),costNum}))
                            if v.num < costNum then
                                numLb:setColor(G_ColorRed)
                                rewardIcon:setColor(G_ColorGray)
                            else
                                numLb:setColor(G_ColorGreenLine)
                            end
                            self.rewardIconTb[v.key][3].num = v.num
                        end
                    end
                end
            end
        else
            self.strongArrow:setVisible(false)
            self.nextStrongLb:setVisible(false)

            self.maxLb:setVisible(true)
            if weaponCfg.skill and self.skillName then
                self.skillName:setString(alienWeaponVoApi:getWeaponSkillName(weaponCfg.skill,weaponVo.sLv))
                self.skillName:setPosition(ccp(self.attInfoLayer:getContentSize().width/2, 38))
            end
            
            if self.rewardIconTb then
                for k,v in pairs(self.rewardIconTb) do
                    if v and v[1] and v[2] then
                        v[1]:removeFromParentAndCleanup(true)
                        v[2]:removeFromParentAndCleanup(true)
                        v[3] = nil
                    end
                    v = nil
                end
                self.rewardIconTb = nil
            end
            if self.skillName2 then
                self.skillName2:setVisible(false)
            end 
            self:removeSkillMvTb()
            if self.advanceBtn then
                self.advanceBtn:setVisible(false)
            end
            if self.costBg then
                self.costBg:setVisible(false)
            end
            if self.rewardTv then
                self.rewardTv:setVisible(false)
            end
        end

    end
end
--添加升级技能动画
function alienWeaponUpgradeTab2:addMvTb()
    self:removeSkillMvTb()

    self.mvTb={}
    local startX=self.attInfoLayer:getContentSize().width/2 - 20
    for i=1,3 do
        local sp1=CCSprite:createWithSpriteFrameName("superEquip_upgrade_name_arrow1.png")
        sp1:setPosition(startX + (i - 1)*20,38)
        self.attInfoLayer:addChild(sp1)
        sp1:setOpacity(50)
        self.mvTb[i]=sp1
        if i == 1 then
            sp1:setOpacity(255)
        else
            sp1:setOpacity(50)
        end
    end
    self.actionSp=0
    local function onActionEnd()
        self.actionSp=self.actionSp + 1
        if(self.actionSp>3)then
            self.actionSp=1
        end

        local fadeOut=CCFadeTo:create(0.2,50)
        local delay=CCDelayTime:create(0.2)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeTo:create(0.2,255)
        local acArr=CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeOut)
        local seq=CCSequence:create(acArr)
        self.mvTb[self.actionSp]:runAction(seq)
    end
    onActionEnd()
end

function alienWeaponUpgradeTab2:removeSkillMvTb()
    if self.mvTb then
        for k,v in pairs(self.mvTb) do
            if v then
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
            end
            v = nil
        end
        self.mvTb=nil
    end
end

function alienWeaponUpgradeTab2:dispose()
    self:removeSkillMvTb()
    if self.rewardIconTb then
        for k,v in pairs(self.rewardIconTb) do
            if v and v[1] and v[2] then
                v[1]:removeFromParentAndCleanup(true)
                v[2]:removeFromParentAndCleanup(true)
                v = nil
            end
        end
        self.rewardIconTb = nil
    end
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.weaponID = nil
    self.lvLb = nil
    self.strongLb = nil
    self.attInfoLayer = nil
    self.skillName = nil
    self.skillName2 = nil

    self.mvTb = nil
    self.actionSp = nil

    self.advanceBtn = nil
    self.costBg = nil
    self.rewardPosTb = nil
    self.maxLb = nil


    self.tv = nil
    self.isAction = nil 
end



