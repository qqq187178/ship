
-- 火焰岛 岛屿信息
fireLandInfoSD=smallDialog:new()
function fireLandInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 485

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")

    spriteController:addPlist("public/superEquip/superEquip_image_1.plist")
    spriteController:addTexture("public/superEquip/superEquip_image_1.pvr.ccz")

    return nc
end

function fireLandInfoSD:init(layerNum,parent,landVo)

    self.layerNum=layerNum
    self.parent = parent
    self.landVo = landVo
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
        spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("fireLand_title").." "..G_LV()..fireLandVoApi:getFireLandLevel(self.landVo),G_t4)
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-90-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapBgSp =CCSprite:create("public/fireLand/fireLand_infoBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapBgSp:setAnchorPoint(ccp(0.5,1))
    mapBgSp:setPosition(bgWidth/2,bgHeight)
    self.blackBg:addChild(mapBgSp)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("fireLand_info1"),
            getlocal("fireLand_info2"),
            getlocal("fireLand_info3"),
            getlocal("fireLand_info4"),
            getlocal("fireLand_info5"),
            getlocal("fireLand_info6",{fireLandVoApi:getConfig("dailyLimit")}),
            getlocal("fireLand_info7"),
            getlocal("fireLand_info8"),
            getlocal("fireLand_info9"),
            getlocal("fireLand_info10"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("world_scene_info"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    infoItem:setPosition(15,bgHeight-40)
    infoItem:setScale(0.9)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    self.blackBg:addChild(btnMenu)

    -- 图标
    local iconSp = fireLandVoApi:getLandSp(G_landType_fireLand)
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(110,bgHeight-125)
    self.blackBg:addChild(iconSp)

    local function showTeamList()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        fireLandVoApi:showAllianceGatherListDialog(self.layerNum)
        fireLandVoApi:setChatNoticeFlag(99)
        self:close()
    end
    local teamListItem = GetButtonItem6("fireLand_gatherFlag.png",showTeamList)
    teamListItem:setAnchorPoint(ccp(0.5,0.5))
    teamListItem:setPosition(bgWidth-iconSp:getPositionX(),iconSp:getPositionY())

    -- 此提示复用系统通知的逻辑判断，省事儿占位99,每天刚开始打的时候，这个按钮加个红点
    if fireLandVoApi:checkShowFireLandIcon()==2 and fireLandVoApi:getChatNoticeFlag(99)==true then
        local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
        noticeSp:setAnchorPoint(ccp(1, 1))
        noticeSp:setPosition(teamListItem:getContentSize().width-16, teamListItem:getContentSize().height-32)
        teamListItem:addChild(noticeSp)
    end

    local posx, posy = teamListItem:getPosition()
    local moveto = CCMoveTo:create(0.5, ccp(posx, posy + 5))
    local moveback = CCMoveTo:create(0.5, ccp(posx, posy))
    local moveArr = CCArray:create()
    moveArr:addObject(moveto)
    moveArr:addObject(moveback)
    local moveSeq = CCSequence:create(moveArr)
    teamListItem:runAction(CCRepeatForever:create(moveSeq))

    local gatherItemBg = CCSprite:createWithSpriteFrameName("fireLand_gatherFlagBg.png")
    gatherItemBg:setPosition(teamListItem:getPositionX(),teamListItem:getPositionY()-teamListItem:getContentSize().height/2)
    self.blackBg:addChild(gatherItemBg)

    self:addMvTb()

    local btnMenu=CCMenu:createWithItem(teamListItem)

    -- 坐标  
    local targetInfo = fireLandVoApi:getLandInfo(G_landType_fireLand)
    local posLb = GetTTFLabelWrap(getlocal("collect_scene_loc",{targetInfo.x,targetInfo.y}),G_t5,CCSizeMake(iconSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    posLb:setAnchorPoint(ccp(0.5,1))
    posLb:setPosition(iconSp:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2*iconSp:getScale())
    self.blackBg:addChild(posLb)

    local bloodLb = GetTTFLabelWrap(getlocal("fireLand_aGather_blood"),G_getLS(22,18),CCSizeMake(bgWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    bloodLb:setAnchorPoint(ccp(0,1))
    bloodLb:setPosition(15,posLb:getPositionY()-posLb:getContentSize().height-30)
    self.blackBg:addChild(bloodLb)

    self.bloodBar = AddProgramTimer(self.blackBg,ccp(bgWidth/2-25,bloodLb:getPositionY()-bloodLb:getContentSize().height/2-32),11,12," ","fireLand_barBg.png","fireLand_bar.png",13,1,1,nil,18,2)
    self.bloodLeftLb = tolua.cast(self.bloodBar:getChildByTag(12),"CCLabelTTF")

    self.leftBarNumLb = GetTTFLabel("",20)
    self.leftBarNumLb:setAnchorPoint(ccp(0,0.5))
    self.leftBarNumLb:setPosition(self.bloodBar:getPositionX()+235,self.bloodBar:getPositionY()+3)
    self.blackBg:addChild(self.leftBarNumLb)

    local function attackHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if attackTankSoltVoApi:checkCanAttackSlot(true,self.layerNum+1)==false then
            do return end
        end
        if fireLandVoApi:checkHasAllianceGatherSlot(true)==false then
            do return end
        end
        landVo.gatherCaptainPos = 1 -- 标记是攻打火焰岛
        worldBaseVoApi:showAttackDialog(self.layerNum+1,landVo.type,landVo,nil,nil,{aGatherTeamId=false})
        self:close()
    end
    local attackItem=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",attackHandler,nil,getlocal("tankAtk"),G_getLS(22,16))
    attackItem:setAnchorPoint(ccp(0.5,0.5))
    attackItem:setPosition(self.dialogWidth/4,-17)
    btnMenu:addChild(attackItem)

    local function gatherHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if allianceVoApi:checkIsHasAlliance(self.layerNum+1)==false then
            do return end
        end
        if attackTankSoltVoApi:checkCanAttackSlot(true,self.layerNum+1)==false then
            do return end
        end
        if fireLandVoApi:checkHasAllianceGatherSlot(true)==false then
            do return end
        end
        landVo.gatherCaptainPos = 1 -- 标记是攻打火焰岛
        worldBaseVoApi:showAttackDialog(self.layerNum+1,landVo.type,landVo)
        self:close()
    end
    local gatherItem=GetButtonItem("eliteShip_goldBtn.png","eliteShip_goldBtnDown.png","eliteShip_goldBtnDown.png",gatherHandler,nil,getlocal("fireLand_aGather_btn"),G_getLS(22,16))
    gatherItem:setAnchorPoint(ccp(0.5,0.5))
    gatherItem:setPosition(self.dialogWidth/4*3,attackItem:getPositionY())
    btnMenu:addChild(gatherItem)

    -- 剩余攻打次数
    local leftTimesLb = GetTTFLabelWrap(getlocal("fireLand_joinTimes",{fireLandVoApi:getLeftJoinTimes(),fireLandVoApi:getConfig("dailyLimit")}),G_getLS(20,16),CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    leftTimesLb:setAnchorPoint(ccp(0.5,0))
    leftTimesLb:setPosition(bgWidth/2,10)
    self.bgLayer:addChild(leftTimesLb)

    btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    self.blackBg:addChild(btnMenu)

    self:refreshBloodInfo()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

end

--添加升级技能动画
function fireLandInfoSD:addMvTb()
    self.mvTb={}
    local startX=self.blackBg:getContentSize().width/2 - 30
    local num = 5
    for i=1,num do
        local sp1=CCSprite:createWithSpriteFrameName("superEquip_upgrade_name_arrow1.png")
        sp1:setPosition(startX + (i - 1)*20,self.blackBg:getContentSize().height-125)
        sp1:setFlipX(true)
        self.blackBg:addChild(sp1)
        self.mvTb[i]=sp1
        if i == num then
            sp1:setOpacity(255)
        else
            sp1:setOpacity(50)
        end
    end
    self.actionSp=num+1
    local function onActionEnd()
        self.actionSp=self.actionSp - 1
        if(self.actionSp<1)then
            self.actionSp=num
        end

        local fadeOut=CCFadeTo:create(0.5,50)
        local delay=CCDelayTime:create(0.2)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeTo:create(0.25,255)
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

function fireLandInfoSD:refreshBloodInfo()
    local leftBlood,maxBlood,leftBarNum = fireLandVoApi:getLifeInfoValue(G_landType_fireLand)
    local per = leftBlood/maxBlood*100
    self.bloodBar:setPercentage(per)
    if self.bloodLeftLb then
        per = string.format("%.2f",per)
        self.bloodLeftLb:setString(per.."%")
    end
    if self.leftBarNumLb then
        self.leftBarNumLb:setString(getlocal("fireLand_bloodNum",{leftBarNum}))
    end
end

function fireLandInfoSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")
    
    spriteController:removePlist("public/superEquip/superEquip_image_1.plist")
    spriteController:removeTexture("public/superEquip/superEquip_image_1.pvr.ccz")

    spriteController:removeTexture("public/fireLand/fireLand_infoBg.jpg")
end




