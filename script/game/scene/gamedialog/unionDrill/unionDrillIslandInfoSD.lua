-- 联合军演 海岛信息
unionDrillIslandInfoSD=smallDialog:new()
function unionDrillIslandInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth=540
    self.dialogHeight=780
    self.data=data
    self.showPlayerImg=true --如果是玩家，可以切换形象和海域界面
    self.groundList={}

    G_ap("boatImage/worldMap/richMineAndLandForm2")
    G_ap("boatImage/worldMap/worldMapBtn")
    G_ap("public/player/playerPhotoChange2")
    G_ap("public/armyUniform/armyUniformImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")

    require "luascript/script/config/gameconfig/worldGroundCfg"
    return nc
end

function unionDrillIslandInfoSD:init(layerNum,islandKey)

    self.layerNum=layerNum
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    local isNpcFlag = unionDrillVoApi:checkIslandIsNpc(islandKey)
    local islandVo = unionDrillVoApi:getMemberData(islandKey)
    local userId = islandVo[1]
    local userName = islandVo[2]
    local userLv = islandVo[3]
    local userPower = islandVo[4]
    local userHeadPic = islandVo[5]
    local userHeadBorder = islandVo[6]
    local userHeadAdd = islandVo[7]
    local userSeaPos = islandVo[8]
    local userLeftLife = islandVo[13] or 0
    local userSeaType = islandVo[10] or 5
    local isMe = userId==playerVoApi:getUid() and userName==playerVoApi:getPlayerName()

    local posX = isNpcFlag==true and 30 or 50
    local posY = self.dialogHeight-(isNpcFlag==true and 30 or 25)
    local iconHeight = 120
    
    if isMe then
        self.type=1
        self.data = {isNpc=false, name="", pic=playerVoApi:getPic(), other=playerVoApi:getPicOther(), curLv=playerVoApi:getPlayerLevel(), rank=0, power=999, allianceName="", x=userSeaPos[1], y=userSeaPos[2], userSeaType=userSeaType}
    elseif isNpcFlag==false then
        self.type=2
        self.data = {isNpc=isNpcFlag, name=userName, uid=userId, pic=userHeadPic, other={bpic=userHeadBorder, apic=userHeadAdd}, curLv=userLv, rank=0, power=userPower, allianceName="", x=userSeaPos[1], y=userSeaPos[2], userSeaType=userSeaType}
    else
        self.type=3
        self.data = {isNpc=isNpcFlag, name=userName, uid=userId, pic=userHeadPic, other={bpic=userHeadBorder, apic=userHeadAdd}, curLv=userLv, rank=0, power=userPower, allianceName="", x=userSeaPos[1], y=userSeaPos[2], userSeaType=userSeaType}
    end

    local bgPic = "newUI_bkg2.png"
    local bgRect = CCRect(266, 60, 1, 1)
    -- if self.data.isNpc==true then
    --     bgPic = "invader_info_bg.png"
    --     bgRect = CCRect(210, 150, 1, 1)
    -- end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgPic,bgRect,function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    G_addSp_noPlist(dialogBg, "public/player/businessCard/player_card_title.png", ccp(self.dialogWidth*0.5, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10)
    dialogBg:addChild(self.closeBtn)
    
    local fontSize = G_getLS(25,22)
    local titleStr = getlocal("playerInfo")
    local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height/2-10))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorWhite)

    -- 起始x坐标
    local startPosX = 28
    local posY=dialogBg:getContentSize().height-60
    -- 头像图片
    local playerPic = playerVoApi:getPlayerPhotoSpGroup2(self.data.pic,{self.data.bpic,self.data.apic},nil,nil)

    local ay=posY-5
    local photoBg=G_addSp(dialogBg, ccp(startPosX,ay), "blueBg.png", {anchorCcp=ccp(0,1), opacity=0})
    local defBkg=G_addSp(photoBg, G_getC(photoBg), "player_photo_img2.png", {anchorCcp=ccp(0.5,0.5), scale=100/150})
        
    playerPic:setAnchorPoint(ccp(0.5,0.5))
    local pw=100
    playerPic:setScale(pw/G_getW(playerPic))
    playerPic:setPosition(G_getC(photoBg))
    photoBg:addChild(playerPic,1)

    fontSize = G_getLS(20,18)
    local oneRowHeight = 35
    local fontPosX = startPosX + 130
    local isRich=false
    
    -- 等级
    local level = tonumber(self.data.curLv)
    local levelLb = GetTTFLabel(G_LV()..level,fontSize-2)
    levelLb:setAnchorPoint(ccp(0.5,1))
    levelLb:setPosition(ccp(photoBg:getContentSize().width/2, self.type==3 and 0 or -4))
    photoBg:addChild(levelLb,1)

    local posX = startPosX
    local nameFontLb = GetTTFLabel(getlocal("alliance_scene_button_info_name").."：",G_t5)
    nameFontLb:setAnchorPoint(ccp(0,1))
    nameFontLb:setPosition(posX+iconHeight+25,posY)
    dialogBg:addChild(nameFontLb)

    local nameLb = GetTTFLabel(unionDrillVoApi:getNpcName(islandKey,userName),G_t5)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(nameFontLb:getPositionX()+nameFontLb:getContentSize().width,nameFontLb:getPositionY()-nameFontLb:getContentSize().height/2)
    nameLb:setColor(G_subTitleColor)
    dialogBg:addChild(nameLb)

    local liftFontStr = isNpcFlag==true and getlocal("unionDrill_npcLife") or getlocal("player_boom_name")
    local leftLifeFontLb = GetTTFLabel(liftFontStr.."：",G_t5)
    leftLifeFontLb:setAnchorPoint(ccp(0,1))
    leftLifeFontLb:setPosition(nameFontLb:getPositionX(),nameFontLb:getPositionY()-nameFontLb:getContentSize().height-20)
    dialogBg:addChild(leftLifeFontLb)

    local leftLifeLb = GetTTFLabel(userLeftLife,G_t5)
    leftLifeLb:setAnchorPoint(ccp(0,0.5))
    leftLifeLb:setPosition(leftLifeFontLb:getPositionX()+leftLifeFontLb:getContentSize().width,leftLifeFontLb:getPositionY()-leftLifeFontLb:getContentSize().height/2)
    leftLifeLb:setColor(G_subTitleColor)
    dialogBg:addChild(leftLifeLb)

    local distanceFontLb = GetTTFLabel(getlocal("near_search_distance").."：",G_t5)
    distanceFontLb:setAnchorPoint(ccp(0,1))
    distanceFontLb:setPosition(nameFontLb:getPositionX(),leftLifeFontLb:getPositionY()-leftLifeFontLb:getContentSize().height-20)
    dialogBg:addChild(distanceFontLb)

    local distanceLb = GetTTFLabel(unionDrillVoApi:getTargetDistance(islandKey)..getlocal("main_ui_direction_nautical_mile"),G_t5)
    distanceLb:setAnchorPoint(ccp(0,0.5))
    distanceLb:setPosition(distanceFontLb:getPositionX()+distanceFontLb:getContentSize().width,distanceFontLb:getPositionY()-distanceFontLb:getContentSize().height/2)
    distanceLb:setColor(G_subTitleColor)
    dialogBg:addChild(distanceLb)

    posY = posY - 160
    local mBkg=G_addScale9Sp(dialogBg, ccp(G_getW(dialogBg)*0.5, posY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 450), {anchorCcp=ccp(0.5,1), chilNum=0} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("world_ground_tip1"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    
    if self.type==1 or self.type==2 then
        local playerBkg
        local selfUsingCard, cd_card = playerVoApi:getUsingCard() -- 名片

        if self.playerImgBtn==nil then
            if self.type == 2 and self.data.userCard and self.data.userCard[1] and self.data.userCard[2] and base.serverTime < self.data.userCard[2] then -- 别的玩家
                -- 玩家名片
                playerBkg = playerVoApi:addCardSp(dialogBg, self.data.userCard[1], self.data.userCard[2], {pos=ccp(G_getW(dialogBg)*0.5, posY), anchorPoint=ccp(0.5, 1),childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
            elseif self.type == 1 and selfUsingCard and selfUsingCard ~= "" and (cd_card == 0 or cd_card > 0 and base.serverTime < cd_card) then
                playerBkg = playerVoApi:addCardSp(dialogBg, selfUsingCard, cd_card, {pos=ccp(G_getW(dialogBg)*0.5, posY), anchorPoint=ccp(0.5, 1),childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
            else
                playerBkg=G_addSp(dialogBg, ccp(G_getW(dialogBg)*0.5, posY), "worldMapInfoBkg.png", {anchorCcp=ccp(0.5,1), childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
            end
            self:initContent(playerBkg, userId)

        end
        local function changeImg()
            if self.showPlayerImg==true then
                self.showPlayerImg=false
                self.playerImgBtn:initWithSpriteFrameName("newBtn_player.png")
                playerBkg:setAnchorPoint(ccp(0.5, 999))
                playerBkg:setVisible(false)
            else
                self.showPlayerImg=true
                self.playerImgBtn:initWithSpriteFrameName("newBtn_seaImg.png")
                playerBkg:setAnchorPoint(ccp(0.5, 1))
                playerBkg:setVisible(true)
            end
        end
        self.playerImgBtn=G_addSp(dialogBg, ccp(G_getW(dialogBg)-15-30, posY-8-30), "newBtn_seaImg.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=changeImg, childNum=6, scale=0.9, touchNum=4})
    end

    startPosX = startPosX + 5
    posY=posY-100

    -- 显示地形
    for i=1,9 do
        local groundX,groundY=self:getPositionByIndex(i)
        local gType=math.random(1,6)
        local function showGroundDetail()
            -- if G_checkClickEnable()==false then
            --     do return end
            -- else
            --     base.setWaitTime=G_getCurDeviceMillTime()
            -- end
            -- worldBaseVoApi:showGroundTypeDetail(self.layerNum+1,gType,groundX,groundY)
        end
        local groundBg
        if(i==5)then
            -- 黄色
            gType = self.data.userSeaType
            groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg_new.png",CCRect(20,20,10,10),showGroundDetail)
        else
            -- 绿色
            groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg_new.png",CCRect(20,20,10,10),showGroundDetail)
        end
        groundBg:setTouchPriority(-(self.layerNum-1)*20-3)
        groundBg:setContentSize(CCSizeMake(120,65))
        local tmpX=(i-1)%3*125+150
        local tmpY=posY-math.floor((i-1)/3)*70
        groundBg:setPosition(ccp(tmpX,tmpY))

        local groundIcon
        if(gType==nil)then
            groundIcon=CCSprite:createWithSpriteFrameName("world_ground_new0.png")
        else
            groundIcon=CCSprite:createWithSpriteFrameName("world_ground_new"..gType..".png")
        end
        groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2))
        groundBg:addChild(groundIcon)

        self.groundList[i]=groundBg
        dialogBg:addChild(groundBg,2)
    end

    if(self.type~=1)then
        self:setArrow()
    end

    posY=posY-220
    local buffDesc
    if(self.type~=1)then
        buffDesc=getlocal("world_ground_buff_title")
    else
        buffDesc=getlocal("world_ground_buff_title_self")
    end
    local buffDescLb=GetTTFLabelWrap(buffDesc,22,CCSizeMake(dialogBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    buffDescLb:setAnchorPoint(ccp(0,0.5))
    buffDescLb:setPosition(ccp(10,posY))
    dialogBg:addChild(buffDescLb)

    posY=posY-45

    local lbW = 220
    -- 地形效果展示
    local attackCfg=worldGroundCfg[self.data.userSeaType]
    for k,v in pairs(attackCfg.attType) do
        local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),22)
        buffLb:setAnchorPoint(ccp(0,0.5))
        buffLb:setPosition(ccp(200,posY))
        dialogBg:addChild(buffLb,2)

        local buffValue=attackCfg.attValue[k].."%"
        if(attackCfg.attValue[k]>=0)then
            buffValue="+"..buffValue
        end
        local buffValueLb=GetTTFLabel(buffValue,22)
        if(attackCfg.attValue[k]>0)then
            buffValueLb:setColor(G_ColorEquipGreen)
        elseif(attackCfg.attValue[k]<0)then
            buffValueLb:setColor(G_ColorRed)
        end
        buffValueLb:setAnchorPoint(ccp(0,0.5))
        buffValueLb:setPosition(ccp(200+buffLb:getContentSize().width+15,posY))
        dialogBg:addChild(buffValueLb,2)
        posY=posY-40
    end

    local function attackHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if unionDrillVoApi:checkCanAttackTroop()==false then
            do return end
        end
        local function operateCallBack()
            self:close()
        end
        unionDrillVoApi:showAttackSetTroopDialog(self.layerNum+1,islandKey,operateCallBack)
    end
    local attackStr = unionDrillVoApi:checkIslandIsNpc(islandKey)==true and getlocal("ac_hyhx_lab5") or getlocal("allianceDomain_war_help")
    local btnPic = unionDrillVoApi:checkIslandIsNpc(islandKey)==true and "newBtn_att.png" or "newBtn_zhuJun.png"
    local attackItem = GetButtonItem(btnPic,btnPic,btnPic,attackHandler,nil,"",22)
    attackItem:setAnchorPoint(ccp(0.5,0.5))
    attackItem:setPosition(self.dialogWidth/2,70)
    attackItem:setScale(0.9)
    G_addWrapLb(attackItem, ccp(33-lbW*0.5, 2), attackStr, 20, lbW, {anchorCcp=ccp(0,1), lbType="center"})

    local btnMenu = CCMenu:createWithItem(attackItem)

    -- 敌方可以侦查
    if unionDrillVoApi:checkIslandIsNpc(islandKey)==true then

        local function scoutHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if unionDrillVoApi:checkCanAttackTroop()==false then
                do return end
            end
            local function scoutCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self:close()
                    eventDispatcher:dispatchEvent("unionDrill.map.refresh",{flag=1})
                end
            end
            socketHelper:unionDrillScout(scoutCallBack,unionDrillVoApi:getMyRoomId(),islandKey)
        end
        local scoutItem = GetButtonItem("newBtn_lookAt.png","newBtn_lookAt.png","newBtn_lookAt.png",scoutHandler,nil,"",22)
        scoutItem:setAnchorPoint(ccp(0.5,0.5))
        scoutItem:setPosition(self.dialogWidth/4,70)
        scoutItem:setScale(0.9)
        attackItem:setPositionX(self.dialogWidth*3/4)

        btnMenu:addChild(scoutItem)
        G_addWrapLb(scoutItem, ccp(33-lbW*0.5, 2), getlocal("scout_btn"), 20, lbW, {anchorCcp=ccp(0,1), lbType="center"})

    -- 自己的显示灭火按钮
    elseif unionDrillVoApi:getMyIslandKey()==islandKey then
        local function fireHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:close()
            unionDrillVoApi:showOutFireDialog(self.layerNum+1,self,islandKey)
        end
        local fireItem = GetButtonItem("newBtn_miehuo.png","newBtn_miehuo.png","newBtn_miehuo.png",fireHandler,nil,"",22)
        fireItem:setAnchorPoint(ccp(0.5,0.5))
        fireItem:setPosition(self.dialogWidth/2,70)
        fireItem:setScale(0.9)

        attackItem:setVisible(false)
        attackItem:setPositionX(-99999)

        btnMenu:addChild(fireItem)
        G_addWrapLb(fireItem, ccp(33-lbW*0.5, 2), getlocal("unionDrill_outFire"), 20, lbW, {anchorCcp=ccp(0,1), lbType="center"})
    end

    btnMenu:setTouchPriority(-(layerNum-1)*20-6)
    btnMenu:setPosition(0,0)
    dialogBg:addChild(btnMenu)

    local function close()
        self:close()
    end
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function unionDrillIslandInfoSD:initContent(playerBkg, userId)
    local playerPic="armyUniform_image_".. armyUniformVoApi:getUserImageId(userId) .. ".png"
    local playerImg=G_addSp2(playerBkg, ccp(G_getW(playerBkg)*0.5, G_getH(playerBkg)*0.5), playerPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
    local scale=math.min(G_getW(playerBkg)/G_getW(playerImg), G_getH(playerBkg)/G_getH(playerImg))
    playerImg:setScale(scale)

    local armyUniformVo = armyUniformVoApi:getUserArmyUniformData(userId)
    
    local bgWidth = G_getW(playerBkg)
    local bgHeight = G_getH(playerBkg)
    
    local tvPosY = 0
    local tvHeight = bgHeight
    
    local sPosY = tvHeight-60
    local yDiff = 100
    
    local equipBgPos = {
        {60, sPosY - yDiff * 1}, -- 帽子
        {60, sPosY - yDiff * 2}, -- 衣服
        {60, sPosY - yDiff * 3}, -- 鞋子
        {bgWidth - 60, sPosY - yDiff * 1}, -- 对讲机
        {bgWidth - 60, sPosY - yDiff * 2}, -- 匕首
        {bgWidth - 60, sPosY - yDiff * 3}, -- 手枪
        {bgWidth / 2, sPosY - yDiff * 3 - 45}, -- 步枪
        {60, sPosY}, -- 饰品
    }
    
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, tvHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local bgScale = 0.67
            
            -- 徽章底框
            local medalBgSp = CCSprite:createWithSpriteFrameName("aum_posBg3.png")
            medalBgSp:setAnchorPoint(ccp(0.5, 0.5))
            medalBgSp:setPosition(equipBgPos[8][1], equipBgPos[8][2])
            medalBgSp:setScale(bgScale)
            cell:addChild(medalBgSp)

            local auId=armyUniformVo.medal
            if auId and tonumber(auId)~=-1 then
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                
                local pic=achievementSelectVoApi:getIcon(auId)
                local medalSp = CCSprite:createWithSpriteFrameName(pic)
                medalSp:setPosition(getCenterPoint(medalBgSp))
                medalBgSp:addChild(medalSp)
                medalSp:setScale(0.8)

                achievementSelectVoApi:addEffSp(medalSp, auId)
            end
            
            for k = 1, armyUniformVoApi:getConfig("equipNums") do
                
                local bgPic = "aum_posBg" .. (k < 7 and 1 or 2) .. ".png"
                
                local equipBgSp = CCSprite:createWithSpriteFrameName(bgPic)
                equipBgSp:setAnchorPoint(ccp(0.5, 0.5))
                equipBgSp:setPosition(equipBgPos[k][1], equipBgPos[k][2])
                equipBgSp:setTag(k)
                equipBgSp:setScale(bgScale)
                cell:addChild(equipBgSp)
                
                local id = armyUniformVoApi:getUserPlanEquipId(userId, k)
                local vo = armyUniformVoApi:getUserArmyUniformVo(userId,id)
                if vo then
                    local iconSp, iconBgTmp = armyUniformVoApi:getIconSp(vo, {bg = 1, parent = self, showType = 3, noLock = 1})
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                else
                    local iconSp = CCSprite:createWithSpriteFrameName("aum_posIcon_"..k..".png")
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local armyUniformTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth - 3, tvHeight), nil)
    armyUniformTv:setPosition(0, 0)
    armyUniformTv:setMaxDisToBottomOrTop(0)
    playerBkg:addChild(armyUniformTv, 1)
end

function unionDrillIslandInfoSD:getPositionByIndex(index)
    local groundX,groundY
    if(index==1)then
        groundX=self.data.x-1
        groundY=self.data.y-1
    elseif(index==2)then
        groundX=self.data.x
        groundY=self.data.y-1
    elseif(index==3)then
        groundX=self.data.x+1
        groundY=self.data.y-1
    elseif(index==4)then
        groundX=self.data.x-1
        groundY=self.data.y
    elseif(index==5)then
        groundX=self.data.x
        groundY=self.data.y
    elseif(index==6)then
        groundX=self.data.x+1
        groundY=self.data.y
    elseif(index==7)then
        groundX=self.data.x-1
        groundY=self.data.y+1
    elseif(index==8)then
        groundX=self.data.x
        groundY=self.data.y+1
    elseif(index==9)then
        groundX=self.data.x+1
        groundY=self.data.y+1
    end
    return groundX,groundY
end

function unionDrillIslandInfoSD:setArrow()
    local direction=worldBaseVoApi:getAttackDirection(self.data.x,self.data.y,playerVoApi:getMapX(),playerVoApi:getMapY())
    if(direction==nil)then
        do return end
    end
    local arrowSP=G_getDirectionSp(direction, true)
    local bgPosX,bgPosY=self.groundList[direction]:getPosition()
    local bgSize=self.groundList[direction]:getContentSize()
    local posX,posY
    if(direction==1)then
        posX=bgPosX+bgSize.width/2
        posY=bgPosY-bgSize.height/2
    elseif(direction==2)then
        posX=bgPosX
        posY=bgPosY-bgSize.height/2
    elseif(direction==3)then
        posX=bgPosX-bgSize.width/2
        posY=bgPosY-bgSize.height/2
    elseif(direction==4)then
        posX=bgPosX+bgSize.width/2
        posY=bgPosY
    elseif(direction==5)then
        posX=bgPosX
        posY=bgPosY
    elseif(direction==6)then
        posX=bgPosX-bgSize.width/2
        posY=bgPosY
    elseif(direction==7)then
        posX=bgPosX+bgSize.width/2
        posY=bgPosY+bgSize.height/2
    elseif(direction==8)then
        posX=bgPosX
        posY=bgPosY+bgSize.height/2
    elseif(direction==9)then
        posX=bgPosX-bgSize.width/2
        posY=bgPosY+bgSize.height/2
    end
    arrowSP:setPosition(ccp(posX,posY))
    self.bgLayer:addChild(arrowSP, 2)
end

function unionDrillIslandInfoSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
        
    spriteController:removePlist("boatImage/worldMap/richMineAndLandForm.plist")
    spriteController:removeTexture("boatImage/worldMap/richMineAndLandForm.pvr.ccz")
end




