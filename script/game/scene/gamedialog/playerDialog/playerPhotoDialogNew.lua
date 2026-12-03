playerPhotoDialogNew=commonDialog:new()
function playerPhotoDialogNew:new(closeCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tv = nil -- 页面上下的滚动区域
    
    self.showTable= nil
    self.cdTable = nil

    self.select = {} -- 选中的头像信息
    self.selectBox = nil -- 选中框

    self.selectBeforeSave = {}--选中未保存的头像信息
    
    self.titleBg = nil

    self.photoTsLb = nil
    self.photoSDesLb = nil

    self.photoBoxTsLb = nil
    self.photoBoxSDesLb = nil

    self.addTsLb = nil
    self.addSDesLb = nil
    self.btnLayerNum=6

    self.iconSize = nil--每个图标的大小
    self.singleNum =  nil--每行个数

    self.btnLayerNum=100

    self.tickUseCdLb = nil

    self.showCardAttFlag = false
    self.showImgAttFlag = false

    self.cardCdLbTb = {}

    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/speedUpProp/speedUpPropUiImage.plist")--绿色使用按钮
    G_ap("boatImage/pressedPkg/newUI_image/newAllianceImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")--旧版聊天框图片
    G_ap("public/player/playerPhotoChange")
    G_ap("public/player/playerPhotoChange2")
    G_ap("public/player/armyUniformEff")
    G_ap("public/buildSkinUI")

    nc.closeCallBack = closeCallBack
    nc.roleTitleIdx = nil

	return nc
end

--设置或修改每个Tab页签
function playerPhotoDialogNew:resetTab()
    local index=0
    -- local sx=120
    local midW=90
    local num = SizeOfTable(self.allTabs)
    local posXTb = G_getIconSequencePosx(2,midW,G_SW/2,num)
    local xtb={posXTb[2], posXTb[3], posXTb[4], posXTb[5], posXTb[1], posXTb[6], posXTb[7]}
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

        tabBtnItem:setPosition(xtb[index+1],G_SH-335)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local tabBtnLb=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        tabBtnLb:setAnchorPoint(ccp(0.5,1))
        tabBtnLb:setFontSize(20)
        tabBtnLb:setPosition(G_getW(tabBtnItem)*0.5, G_getLS(0, -10))
        index=index+1
    end
    self.selectedTabIndex = 0
end


function playerPhotoDialogNew:getTabBtnPic(tabNum,tabIdx,worldCup)
    return "player_photo_tab"..tabIdx..tabIdx..".png", "player_photo_tab"..tabIdx..".png"
end

function playerPhotoDialogNew:getTabLbColor(state) --1 未选中 2 选中
    if state == 1 then
        return G_tabTitleColorUnselected
    elseif state == 2 then
        return G_ColorWhite
    end
end

function playerPhotoDialogNew:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    if self.selectBox ~= nil then
        self.selectBox:stopAllActions()
        self.selectBox:removeFromParentAndCleanup(true)
        self.selectBox = nil
    end

    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:resetShowTable()
            if self.tv then
                self.tv:reloadData()
            end
        else
            v:setEnabled(true)
        end
    end

    local curTv=self.tv
    if idx==4 then
        curTv=self.tv2
        self.playerArmyLayer:setPositionX(0)
        self.playerArmyLayer:setVisible(true)
        self.menuItemUse:setVisible(false)
        if G_isNull(self.roleTitleLayer) == false then
            self.roleTitleLayer:setPositionX(-9999)
            self.roleTitleLayer:setVisible(false)
        end
    elseif idx==5 then
        self.playerArmyLayer:setPositionX(9999)
        self.playerArmyLayer:setVisible(false)
        self.menuItemUse:setVisible(true)
        if G_isNull(self.roleTitleLayer) == false then
            self.roleTitleLayer:setPositionX(0)
            self.roleTitleLayer:setVisible(true)
        end
    else
        self.playerArmyLayer:setPositionX(9999)
        self.playerArmyLayer:setVisible(false)
        if G_isNull(self.roleTitleLayer) == false then
            self.roleTitleLayer:setPositionX(-9999)
            self.roleTitleLayer:setVisible(false)
        end
        self.menuItemUse:setVisible(true)
    end

    self:resetCardTab()

    local tvX,tvY=curTv:getPosition()
    local topY=tvY+curTv:getViewSize().height
    local topHeight=self.bgSize.height-topY
    self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
    self.topforbidSp:setPosition(0,topY)
    self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))
    self:tabClickColor(idx)
end

function playerPhotoDialogNew:resetCardTab()
    local titlePicStr = "player_photo_img4.png"
    local usingCard = playerVoApi:getUsingCard()

    if self.selectedTabIndex == 6 then -- 名片页签
        titlePicStr = "player_card_title.png"
        if G_isNull(self.playerCardLayer) == false then
            self.playerCardLayer:setPositionX(0)
            self.playerCardLayer:setVisible(true)
        end
    else
        if usingCard == nil or usingCard == "" then
        else
            titlePicStr = "player_card_title.png"
        end
        if G_isNull(self.playerCardLayer) == false then
            self.playerCardLayer:setPositionX(-9999)
            self.playerCardLayer:setVisible(false)
        end
    end

    if self.titleBg then
        G_changeSprite(self.titleBg, titlePicStr)
    end

    -- 形象页签下面的底
    if self.selectedTabIndex == 4 then
        if G_isNull(self.tab5Bkg) == false then
            self.tab5Bkg:removeFromParentAndCleanup(true)
            self.tab5Bkg = nil
        end
        if usingCard == nil or usingCard == "" then
            self.tab5Bkg=G_addSp_noPlist(self.bgLayer, "public/player/player_army_bkg.jpg", ccp(0, G_SH-320), {anchorCcp=ccp(0,1), childNum=0})
            self.tab5Bkg:setScaleY((G_SH-320)/G_getH(self.tab5Bkg))
        else
            self.tab5Bkg=playerVoApi:addCardSp(self.bgLayer, usingCard, nil, {isShow=true, isBig=true, childNum=0, pos=ccp(G_SW/2, G_SH-285), anchorPoint=ccp(0.5, 1)})
        end
    else
        if self.tab5Bkg then
            self.tab5Bkg:setVisible(false)
        end
    end
end

function playerPhotoDialogNew:resetShowTable()
    self.showTable = {}
    self.cdTable = {}
    self.iconSize = 100
    self.singleNum = 5--每行个数
    if self.selectedTabIndex == 0 then
        self.showTable[1] = playerVoApi:getPhotoCfgByType("old")
        self.showTable[2] = playerVoApi:getPhotoCfgByType("level") -- 等级头像
        self.showTable[3] = playerVoApi:getPhotoCfgByType("vip")  -- vip头像
        self.showTable[4] = playerVoApi:getPhotoCfgByType("prop")
    elseif self.selectedTabIndex == 1 then
        self.showTable = playerVoApi:getPhotoOtherCfgByType(1)
    elseif self.selectedTabIndex == 2 then
        self.showTable = playerVoApi:getPhotoOtherCfgByType(2)
    elseif self.selectedTabIndex == 3 then
        self.showTable = playerVoApi:getPhotoOtherCfgByType(3)
        self.iconSize = 150
        self.singleNum = 3
    end
end

function playerPhotoDialogNew:initTableView()
    if self.panelLineBg  then
        self.panelLineBg:setVisible(false)
    end
    
    self:resetShowTable()
    
    local titleBgY = G_SH - 90
    self.titleBg=G_addSp(self.bgLayer, ccp(0,titleBgY), "player_photo_img4.png", {anchorCcp=ccp(0,1), childNum=9, noTouch=true})
    local titleBgH = self.titleBg:getContentSize().height

    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("playerPhoto_tip6"),getlocal("playerPhoto_tip5"),"",getlocal("playerPhoto_tip4"),"",getlocal("playerPhoto_tip3"),"",getlocal("playerPhoto_tip2"),"",getlocal("playerPhoto_tip1"),"\n"}
        local tabColor={}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(self.titleBg:getContentSize().width - 30,titleBgH - 10))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.titleBg:addChild(infoBtn)


    local photo,photoTs = playerVoApi:getPic(true)
    local photoBoxAdd,photoBoxAddTs = playerVoApi:getPicOther()
    local photoBox = photoBoxAdd[1]
    local photoAdd = photoBoxAdd[2]
    local photoBoxTs = photoBoxAddTs[1]
    local photoAddTs = photoBoxAddTs[2]

    if photo and photoTs then
        self.select[1] = {"p"..photo,photoTs}
    end
    if photoBox and photoBoxTs then
        self.select[2] = {photoBox,photoBoxTs}
    end
    if photoAdd and photoAddTs then
        self.select[3] = {photoAdd,photoAddTs}
    end
    if photoBoxAdd[3] and photoBoxAddTs[3] then
        self.select[4] = {photoBoxAdd[3],photoBoxAddTs[3]}
    end

    local photoBg=CCSprite:createWithSpriteFrameName("player_photo_img2.png")
    photoBg:setAnchorPoint(ccp(0.5,0.5))
    photoBg:setPosition(ccp(100,titleBgH/2))
    photoBg:setTag(11)
    self.titleBg:addChild(photoBg)

    self.selectBeforeSave = {photo,photoBox,photoAdd}
    local photoSp = playerVoApi:getPhotoContainer(photo,photoBox,photoAdd,playerVoApi:getUid(),"changePicBgBox.png")
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    photoSp:setScale(photoBg:getContentSize().height/photoSp:getContentSize().height)
    photoSp:setPosition(getCenterPoint(photoBg))
    photoBg:addChild(photoSp,1)
    photoSp:setTag(1)

    local lbX = 200
    local fontSize = G_getLS(20, 16)

    --头像框名字
    local pBLb = GetTTFLabel(getlocal("playerPhoto_b")..":", fontSize)
    pBLb:setAnchorPoint(ccp(0,0))
    pBLb:setPosition(lbX,titleBgH/2 + 15)
    self.titleBg:addChild(pBLb)

    local defaultPic = playerVoApi:getDefaultPic(2)
    local isNull = true --是否默认没有
    if defaultPic then
        local cfg = playerVoApi:getPhotoCfgById(defaultPic)
        if cfg and cfg.icon and cfg.icon ~= "" then
            isNull = false
        end
    end

    --头像框时效
    --没有选项或选项为空选项
    if photoBox == nil or (photoBox == defaultPic and isNull == true) then
        self.photoBoxTsLb = GetTTFLabel(getlocal("fight_content_null"), fontSize)

        self.photoBoxSDesLb = GetTTFLabel(getlocal("fight_content_null"), fontSize)
        self.photoBoxSDesLb:setVisible(false)

    elseif photoBox then
        if photoBoxTs == 0 then
            self.photoBoxTsLb = GetTTFLabel("("..getlocal("foreverTime")..")", fontSize)
            self.photoBoxTsLb:setColor(G_ColorGreenLine)
        elseif photoBoxTs > 0 and base.serverTime < photoBoxTs then
            self.photoBoxTsLb = GetTTFLabel(GetTimeForItemStr(photoBoxTs - base.serverTime), fontSize)
            self.photoBoxTsLb:setColor(G_ColorYellow2)
        else
            self.photoBoxTsLb = GetTTFLabel("("..getlocal("activity_bindcontinueRecharge_over")..")", fontSize)
            self.photoBoxTsLb:setColor(G_ColorRed)
        end

        self.photoBoxSDesLb = GetTTFLabel(playerVoApi:getUnlockStr(photoBox), fontSize)
    end
    self.photoBoxTsLb:setAnchorPoint(ccp(0,0))
    self.photoBoxTsLb:setPosition(pBLb:getPositionX()+pBLb:getContentSize().width + 5,pBLb:getPositionY())
    self.titleBg:addChild(self.photoBoxTsLb)

    self.photoBoxSDesLb:setAnchorPoint(ccp(0,1))
    self.photoBoxSDesLb:setPosition(lbX,titleBgH/2 + 3)
    self.titleBg:addChild(self.photoBoxSDesLb)
    self.photoBoxSDesLb:setColor(G_ColorBlue)
    
    --头像来源    
    self.photoSDesLb = GetTTFLabel(playerVoApi:getUnlockStr("p"..photo), fontSize)
    self.photoSDesLb:setAnchorPoint(ccp(0,0))
    self.photoSDesLb:setPosition(lbX,pBLb:getPositionY() + pBLb:getContentSize().height + 10)
    self.titleBg:addChild(self.photoSDesLb)
    self.photoSDesLb:setColor(G_ColorBlue)


    --头像名字
    local photoLb = GetTTFLabel(getlocal("playerPhoto_p")..":", fontSize)
    photoLb:setAnchorPoint(ccp(0,0))
    photoLb:setPosition(lbX,self.photoSDesLb:getPositionY() + self.photoSDesLb:getContentSize().height + 10)
    self.titleBg:addChild(photoLb)
    --头像时效
    if photoTs == 0 then
        self.photoTsLb = GetTTFLabel("("..getlocal("foreverTime")..")", fontSize)
        self.photoTsLb:setColor(G_ColorGreenLine)
    elseif photoTs > 0 and base.serverTime < photoTs then
        self.photoTsLb = GetTTFLabel(GetTimeForItemStr(photoTs - base.serverTime), fontSize)
        self.photoTsLb:setColor(G_ColorYellow2)
    else
        self.photoTsLb = GetTTFLabel("("..getlocal("activity_bindcontinueRecharge_over")..")", fontSize)
        self.photoTsLb:setColor(G_ColorRed)
    end

    self.photoTsLb:setAnchorPoint(ccp(0,0))
    self.photoTsLb:setPosition(photoLb:getPositionX()+photoLb:getContentSize().width + 5,photoLb:getPositionY())
    self.titleBg:addChild(self.photoTsLb)
    

    --挂饰名字
    local addLb = GetTTFLabel(getlocal("playerPhoto_a")..":", fontSize)
    addLb:setAnchorPoint(ccp(0,1))
    addLb:setPosition(lbX,self.photoBoxSDesLb:getPositionY() - self.photoBoxSDesLb:getContentSize().height-10)
    self.titleBg:addChild(addLb)

    defaultPic = playerVoApi:getDefaultPic(3)
    isNull = true --是否默认没有
    if defaultPic then
        local cfg = playerVoApi:getPhotoCfgById(defaultPic)
        if cfg and cfg.icon and cfg.icon ~= "" then
            isNull = false
        end
    end

    --头像框时效
    --没有选项或选项为空选项
    if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then --GM
        self.addTsLb = GetTTFLabel("("..getlocal("foreverTime")..")", fontSize)
        self.addTsLb:setColor(G_ColorGreenLine)
        self.addSDesLb = GetTTFLabel(getlocal("gmAddDesc"), fontSize)
    elseif photoAdd == nil or (photoAdd == defaultPic and isNull == true) then
        self.addTsLb = GetTTFLabel(getlocal("fight_content_null"), fontSize)
        self.addSDesLb = GetTTFLabel(getlocal("fight_content_null"), fontSize)
        self.addSDesLb:setVisible(false)
    elseif photoAdd then
        --挂饰时效
        if photoAddTs == 0 then
            self.addTsLb = GetTTFLabel("("..getlocal("foreverTime")..")", fontSize)
            self.addTsLb:setColor(G_ColorGreenLine)
        elseif photoAddTs > 0 and base.serverTime < photoAddTs then
            self.addTsLb = GetTTFLabel(GetTimeForItemStr(photoAddTs - base.serverTime), fontSize)
            self.addTsLb:setColor(G_ColorYellow2)
        else
            self.addTsLb = GetTTFLabel("("..getlocal("activity_bindcontinueRecharge_over")..")", fontSize)
            self.addTsLb:setColor(G_ColorRed)
        end
        self.addSDesLb = GetTTFLabel(playerVoApi:getUnlockStr(photoAdd), fontSize)
    end
    self.addTsLb:setAnchorPoint(ccp(0,1))
    self.addTsLb:setPosition(addLb:getPositionX()+addLb:getContentSize().width + 5,addLb:getPositionY())
    self.titleBg:addChild(self.addTsLb)
    

    --挂饰来源
    self.addSDesLb:setAnchorPoint(ccp(0,1))
    self.addSDesLb:setPosition(lbX,addLb:getPositionY() - addLb:getContentSize().height - 10)
    self.addSDesLb:setDimensions(CCSizeMake(400, 0))
    self.addSDesLb:setHorizontalAlignment(kCCTextAlignmentLeft)
    self.titleBg:addChild(self.addSDesLb)
    self.addSDesLb:setColor(G_ColorBlue)

    titleBgY = titleBgY-titleBgH - G_getLS(120, 135)
    local tvY = 128
    local function callBack(...)
		return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,titleBgY-tvY),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,125))
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:resetForbidLayer()


    local function use()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        PlayEffect(audioCfg.mouseClick)

        -- 称号单独处理
        if self.selectedTabIndex == 5 then
            if roleTitleVoApi:getTitleStatus(self.roleTitleIdx) == -1 then
                G_showTipsDialog(getlocal("player_roleTitle_prompt1"))
                do return end
            end
            if roleTitleVoApi:getTitleStatus(self.roleTitleIdx) == 2 then
                G_showTipsDialog(getlocal("player_roleTitle_prompt2"))
                do return end
            end
            local function requestCallBack()
                G_showTipsDialog(getlocal("save_success"))
                if self:checkCanRefresh() == false then
                    do return end
                end
                local recordPoint = self.tv3:getRecordPoint()
                self.tv3:reloadData()
                self.tv3:recoverToRecordPoint(recordPoint)
            end
            roleTitleVoApi:requestSet(requestCallBack,self.roleTitleIdx)
            do return end
        end
        
        for i=1,4 do
            if self.select[i] then
                local id = self.select[i][1]
                if i == 3 and GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
                    local photoBoxAdd = playerVoApi:getPicOther()
                    if photoBoxAdd and photoBoxAdd[2] ~= id then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changePlayerAddTip_Gm"),30)
                        do return end
                    end
                end

                if playerVoApi:checkIfLockById(id) == false then
                    local ptype = string.sub(id,1,1)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_photo_useError_"..ptype),30)
                    do return end
                end
            end
        end
        
        local sendFlag = false
        for i=1,3 do
            if self:checkIfSelectedIsUsed(i) == false then
                sendFlag = true
                break
            end
        end
        
        local recodeFlag = false
        if self:checkIfSelectedIsUsed(4) == false then 
            recodeFlag = true
        end
                
        if recodeFlag == true then
            local dataKey = "chatBox"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local saveValue = self.select[4] and self.select[4][1] or ""
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,saveValue)
            CCUserDefault:sharedUserDefault():flush()
            if sendFlag == false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                self:close()
            end
        end

        if sendFlag == true then
            local function afterUsedCall(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.userinfo then
                        base:cancleWait()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                        self:close()
                    end
                end
            end
            base:setWait()
            
            local card, cardCd = playerVoApi:getUsingCard()
            local cardParam = nil
            if (card and card ~= "") and (cardCd == 0 or (cardCd > 0 and base.serverTime < cardCd)) then
                cardParam = card
            end
            socketHelper:changePlayerPhoto(self.select[1] and self.select[1][1] or playerVoApi:getDefaultPic(1),afterUsedCall,self.select[2] and self.select[2][1] or "",self.select[3] and self.select[3][1] or "",nil,cardParam)
        end
    end
    G_addSp(self.bgLayer, ccp(0,0), "player_photo_img1.png", {anchorCcp=ccp(0,0), childNum=6})
    self.menuItemUse = GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",use,nil,getlocal("collect_border_save"),22)

    local useBtn = CCMenu:createWithItem(self.menuItemUse)
    useBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    useBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,62))
    self.bgLayer:addChild(useBtn, 7)
    self.menuItemUse:setEnabled(false)

    self:initPlayerArmy() -- 军装形象
    self:initRoleTitleLayer() -- 称号

    self.selectCardProp = 1
    self:initCardLayer() -- 名片
    
    self:tabClick(4)
end

function playerPhotoDialogNew:getDefID()
    local useImg = armyUniformVoApi:getImageId()
    local imageList = armyUniformVoApi:getImageList()
    for k, v in pairs(imageList) do
        if v.iid == useImg then
            do return k end
        end
    end
end

function playerPhotoDialogNew:initPlayerArmy()
    if self.playerArmyLayer then
        self.playerArmyLayer:removeFromParentAndCleanup(true)
        self.playerArmyLayer=nil
    end
    self.playerArmyLayer=CCNode:create()
    self.bgLayer:addChild(self.playerArmyLayer, 8)

    local bw=G_SW
    local bh=G_SH-420

    -- local defId=armyUniformVoApi:getConfig("imageList")[armyUniformVoApi:getImageId()].index
    local defId=self:getDefID()
    self.playerArmySix = self.playerArmySix or defId
    local imageList = armyUniformVoApi:getImageList()
    local infoData = imageList[self.playerArmySix]
    self:addRoleImage(self.playerArmyLayer, infoData.iid, bw, bh) -- 人物形象

    -- 形象属性
    local attrTb=infoData.attr or {}
    local attrLen=#attrTb
    if attrLen>0 then
        local sxBkg=G_addScale9Sp(self.playerArmyLayer, ccp(G_SW-10, bh), "player_photo_img3.png", CCRect(108, 70, 2, 2), CCSizeMake(216, 140), {anchorCcp=ccp(1,1)} )
        local sxBtn

        local function showSXInfo()
            if self.showImgAttFlag==true then
                sxBkg:setVisible(false)
                self.showImgAttFlag = false
                sxBtn:setScaleY(-1)
            else
                sxBkg:setVisible(true)
                self.showImgAttFlag = true
                sxBtn:setScaleY(1)
            end
    
            -- sxBtn:setPosition(30, attY)
        end
        sxBkg:setVisible(self.showImgAttFlag)
        sxBtn =G_addSp(self.playerArmyLayer, ccp(G_SW-40, bh), "build_skin_ui_skin_btn.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=showSXInfo})
        sxBtn:setScaleY(self.showImgAttFlag == true and 1 or -1)

        local titelLb=G_addLb(sxBkg, ccp(G_getW(sxBkg)*0.5, G_getH(sxBkg)-15), getlocal("player_army_attr"), 18, {anchorCcp=ccp(0.5,0.5)})

        attrLen=#attrTb
        sxBkg:setContentSize(CCSizeMake(216, 140+(attrLen-2)*45))
        titelLb:setPositionY(G_getH(sxBkg)-15)

        for i=1,attrLen do
            local cfg=armyUniformVoApi:getConfig("imageAttrList")[attrTb[i]]
            local name=getlocal("ship_name"..cfg.shipType).." "..getlocal("property_"..cfg.attr)
            G_addWrapLb(sxBkg, ccp(5, G_getH(sxBkg)-60-45*(i-1)), name, G_getLS(18,16), 150, {anchorCcp=ccp(0,0.5)})
            local value=math.abs(cfg.value)<1 and (cfg.value*100).."%" or cfg.value
            local valueStr=cfg.value>0 and "+"..value or value
            G_addLb(sxBkg, ccp(160, G_getH(sxBkg)-60-45*(i-1)), valueStr, 20, {anchorCcp=ccp(0,0.5), fColor=cfg.value<0 and G_ColorRed or G_ColorGreenNew})
        end
    end

    local function replaceHandler()
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                -- eventDispatcher:dispatchEvent("armyUniform.plan.refresh", {rType = 1})
                self:initPlayerArmy()
            end
        end
        socketHelper:armyUniformImageSet(requestCallBack, infoData.iid)
    end

    local function unlockHandler()
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                if infoData.unlockType==1 and infoData.param > 0 then
                    playerVoApi:setGems(playerVoApi:getGems() - infoData.param)
                elseif infoData.unlockType==2 then
                    local needItem=FormatItem(infoData.unlockProp)[1]
                    bagVoApi:useItemNumId(needItem.id, needItem.num)
                end
                self:initPlayerArmy()
            end
        end
        socketHelper:armyUniformImageUnlock(requestCallBack, infoData.iid)
    end

    local function unlockHandler_gold()
        
        local function okHandler()
            local costGems = infoData.param
            local needGems = costGems - playerVoApi:getGems()
            if needGems > 0 then
                GemsNotEnoughDialog(nil, nil, needGems, self.layerNum + 1, costGems)
            else
                unlockHandler()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), okHandler, getlocal("dialog_title_prompt"), getlocal("armyUniform_buyPrompt2", {infoData.param}), nil, self.layerNum + 1)
    end

    local function unlockHandler_prop()
        unlockHandler()
    end

    G_addSp(self.playerArmyLayer, ccp(0,0), "player_photo_img1.png", {anchorCcp=ccp(0,0)})
    local isUnlockTmp = armyUniformVoApi:checkImageUnlock2(infoData.iid)
    if self.playerArmySix==defId then
        local btn=G_addBtn(self.playerArmyLayer, self.layerNum, ccp(G_SW*0.5,62), getlocal("player_army_used"), "newUI_btn4.png", "newUI_btn4.png", function()end, {anchorCcp=ccp(0.5,0.5)})
        btn:setEnabled(false)
    elseif isUnlockTmp==true then
        G_addBtn(self.playerArmyLayer, self.layerNum, ccp(G_SW*0.5,62), getlocal("activation"), "newUI_btn4.png", "newUI_btn4.png", replaceHandler, {anchorCcp=ccp(0.5,0.5)})
    elseif infoData.unlockType==1 then
        G_addBtn(self.playerArmyLayer, self.layerNum, ccp(G_SW-100,62), getlocal("buy"), "newUI_btn4.png", "newUI_btn4.png", unlockHandler_gold, {anchorCcp=ccp(0.5,0.5)})
    elseif infoData.unlockType==2 then
        local btn=G_addBtn(self.playerArmyLayer, self.layerNum, ccp(G_SW-100,62), getlocal("activity_fbReward_unlock"), "newUI_btn4.png", "newUI_btn4.png", unlockHandler_prop, {anchorCcp=ccp(0.5,0.5)})
        local needItem=FormatItem(infoData.unlockProp)[1]
        local hasNum=bagVoApi:getItemNumId(needItem.id)
        btn:setEnabled(hasNum>=needItem.num)

        local function gotoFun()
            local params = {needItem=needItem, layerNum=self.layerNum+1}
            G_showItemGetWaySD(params)
        end
        if hasNum<needItem.num then
            G_addBtn(self.playerArmyLayer, self.layerNum, ccp(G_SW-200,62), "", "newUI_plusBtn.png", "newUI_plusBtn.png", gotoFun, {anchorCcp=ccp(1,0.5)})
        end

        local nameBkg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(50,10,1,1),function()end)
        nameBkg:setContentSize(CCSize(G_SW-30-200-36, G_getLS(36,50)))
        nameBkg:setAnchorPoint(ccp(0,0.5))
        nameBkg:setPosition(30, 62)
        self.playerArmyLayer:addChild(nameBkg, 3)
        local addStr=getlocal("ac_allianceshare_lab11", {hasNum, needItem.num})
        G_addWrapLb(nameBkg, ccp(5, G_getH(nameBkg)*0.5), needItem.name..addStr, G_getLS(20,18), G_getW(nameBkg)-10, {anchorCcp=ccp(0,0.5)})

    end

    local iconBkg=G_addScale9Sp(self.playerArmyLayer, ccp(0, 125), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 90), {anchorCcp=ccp(0,0)} )
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW,90),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,0))
    iconBkg:addChild(self.tv2)
    self.tv2:setMaxDisToBottomOrTop(120)

    if self.tv2recordPoint then
        self.tv2:recoverToRecordPoint(self.tv2recordPoint)
    end
end

-- 形象
function playerPhotoDialogNew:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local imageList = armyUniformVoApi:getImageList()
        return #imageList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(105, 90)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function selectFun(a,b,tag)
            if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
                self.playerArmySix=tag
                self.tv2recordPoint=self.tv2:getRecordPoint()
                self:initPlayerArmy()
            end
        end

        local cw=90
        local ch=90
        local imageList = armyUniformVoApi:getImageList()
        local info=imageList[idx+1]
        local bkg=G_addSp(cell, ccp(cw*0.5+10, ch*0.5), G_iconBkg_new_tb[info.quality or 1], {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=selectFun, tag=idx+1})
        bkg:setScale(80/G_getW(bkg))
        local playerPic="armyUniform_image_s"..info.iid .. ".png"
        local icon=G_addSp(bkg, G_getC(bkg), playerPic, {anchorCcp=ccp(0.5,0.5)})
        -- icon:setScale(80/G_getH(icon)) 

        if self.playerArmySix==idx+1 then
            G_addSp(cell, ccp(cw*0.5+10, ch*0.5), "player_photo_select.png", {anchorCcp=ccp(0.5,0.5)})
        end

        if info.isNew then
            G_addSp(cell, ccp(G_getPx(bkg)-cw*0.5, G_getPy(bkg)+ch*0.5), "player_photo_new.png", {anchorCcp=ccp(0,1)})
        end

        local isUnlockTmp = armyUniformVoApi:checkImageUnlock2(info.iid)
        if isUnlockTmp==false then
            G_addScale9Sp(cell, ccp(cw*0.5+10, ch*0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(cw,ch), {anchorCcp=ccp(0.5,0.5), childNum=5} )
        end


        -- 负熵值
        local imageCfg = armyUniformCfg.imageList[info.iid]
        if imageCfg.et then
            local txtBg = G_addSp(cell,ccp(G_getPx(bkg)+40, G_getPy(bkg)+40),"newUI_txtBg.png",{anchorCcp = ccp(1, 1), childNum=2})
            local numlb = G_addLb(txtBg, ccp(G_getW(txtBg)-10, G_getH(txtBg)/2), imageCfg.et, 18, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(244, 135, 57)})
            local eIcon = G_addSp(txtBg,ccp(G_getW(txtBg)-30, G_getPy(numlb)),"entropy_expIcon.png",{anchorCcp = ccp(0.5,0.5), scale=0.28})
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    
    end
end

--顶部和底部的遮挡层
function playerPhotoDialogNew:resetForbidLayer()
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        local topY=tvY+self.tv:getViewSize().height
        local topHeight=self.bgSize.height-topY
        self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
        self.topforbidSp:setPosition(0,topY)

        self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))
    end
end


function playerPhotoDialogNew:updateBtn()
    if self.selectedTabIndex == 5 then
        local bRet = roleTitleVoApi:checkIfCanSet(self.roleTitleIdx)
        self.menuItemUse:setEnabled(bRet)
        do return end
    end

    for i=1,4 do
        if self:checkIfSelectedIsUsed(i) == false then
            self.menuItemUse:setEnabled(true)
            do return end
        end
    end
    self.menuItemUse:setEnabled(false)
end

--判断当前选择的是否就是正在使用的index
function playerPhotoDialogNew:checkIfSelectedIsUsed(index)
    if self.selectedTabIndex==5 then
        return
    end
    local id
    if index == 1 then
        id = "p"..playerVoApi:getPic()
    else
        local photoBoxAdd = playerVoApi:getPicOther()
        id = photoBoxAdd[index-1]
    end
    if id == nil and self.select[index] == nil then
        return true
    elseif id and self.select[index] and id == self.select[index][1] then
        return true
    elseif id == nil and self.select[index] and self.select[index][1] == playerVoApi:getDefaultPic(index) then
        return true
    elseif id and self.select[index] == nil and id == playerVoApi:getDefaultPic(index) then
        return true
    end
    return false
end

function playerPhotoDialogNew:resetSelectedBox(cell,tag)
    if self.selectBox ~= nil then
        self.selectBox:stopAllActions()
        self.selectBox:removeFromParentAndCleanup(true)
        self.selectBox = nil
    end
  
    if cell ~= nil and tag ~= nil then
        local icon = tolua.cast(cell:getChildByTag(tag),"CCSprite")
        if icon then
            self.selectBox =CCSprite:createWithSpriteFrameName("player_photo_select.png")
            local scale = (icon:getContentSize().width + 30)/self.selectBox:getContentSize().width
            self.selectBox:setPosition(getCenterPoint(icon))
            self.selectBox:setScale(scale)
            icon:addChild(self.selectBox,100)
            
            local scaleTo1=CCScaleTo:create(1.2,scale+0.05,scale+0.05)
    
            local scaleTo2=CCScaleTo:create(1.2,scale,scale)
    
            local seq=CCSequence:createWithTwoActions(scaleTo1,scaleTo2)
            self.selectBox:runAction(CCRepeatForever:create(seq))
        end
    end
end

--刷新上部分玩家装扮信息
function playerPhotoDialogNew:updateTitleShow(updateIndex)
    local index = self.selectedTabIndex + 1
    if updateIndex then
        index = updateIndex
    end
    if index == 4 or index==5 then
        do  return  end
    end
    local showId,showTs
    if self.select[index] then
        showId = self.select[index][1]
        showTs = self.select[index][2]
    end
    
    local photoBg = tolua.cast(self.titleBg:getChildByTag(11),"CCSprite")
    local oldPhotoSp = photoBg:getChildByTag(1)
    if oldPhotoSp then
        oldPhotoSp:stopAllActions()
        oldPhotoSp:removeFromParentAndCleanup(true)
        oldPhotoSp = nil
    end
    local defaultPic = playerVoApi:getDefaultPic(index)
    local isNull = true --是否默认没有
    local dCfg
    if defaultPic then
        dCfg = playerVoApi:getPhotoCfgById(defaultPic)
        if dCfg and dCfg.icon and dCfg.icon ~= "" then
            isNull = false
        end
    end

    local photo,photoBox,photoAdd
    if self.select[1] then
        photo =  self.select[1]
    else
        photo = playerVoApi:getDefaultPic(1)
    end
    if self.select[2] then
        photoBox =  self.select[2]
    else
        photoBox = playerVoApi:getDefaultPic(2)
    end
    if self.select[3] then
        photoAdd =  self.select[3]
    else
        photoAdd = playerVoApi:getDefaultPic(3)
    end

    --没有选项或选项为空选项
    if showId == nil or (showId == defaultPic and isNull == true) then
        self.selectBeforeSave[index] = nil
        if index == 1 then
            self.photoTsLb:setString(getlocal("fight_content_null"))
            self.photoTsLb:setColor(G_ColorWhite)
            self.photoSDesLb:setString(getlocal("fight_content_null"))
            self.photoSDesLb:setVisible(false)

            if dCfg then
                self.selectBeforeSave[1] = defaultPic
            end
        elseif index == 2 then
            self.photoBoxTsLb:setString(getlocal("fight_content_null"))
            self.photoBoxTsLb:setColor(G_ColorWhite)
            self.photoBoxSDesLb:setString(getlocal("fight_content_null"))
            self.photoBoxSDesLb:setVisible(false)
        elseif index == 3 then
            if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
                self.addTsLb:setString("("..getlocal("foreverTime")..")")
                self.addTsLb:setColor(G_ColorGreenLine)
                self.addSDesLb:setString(getlocal("gmAddDesc"))
            else
                self.addTsLb:setString(getlocal("fight_content_null"))
                self.addTsLb:setColor(G_ColorWhite)
                self.addSDesLb:setString(getlocal("fight_content_null"))
                self.addSDesLb:setVisible(false)
            end
        end      
    elseif showId then
        local desStr = playerVoApi:getUnlockStr(showId)
        local isLock = playerVoApi:checkIfLockById(showId)
        local cfg = playerVoApi:getPhotoCfgById(showId)
        local showStr,showColor
        local desColor = G_ColorBlue

        if isLock == false then
            local pcent
            if cfg.level then
                pcent = G_LV()..getlocal("scheduleChapter",{playerVoApi:getPlayerLevel(),cfg.level})
            elseif cfg.vip then
                pcent = getlocal("vipTitle")..getlocal("scheduleChapter",{playerVoApi:getVipLevel(),cfg.vip})
            end

            if pcent then
                showStr = "("..getlocal("backstage12013")..pcent..")"
            else
                showStr = "("..getlocal("backstage12013")..")"
            end
            showColor = G_ColorRed
            desColor = G_ColorRed
        elseif showTs == 0 then
            showStr = "("..getlocal("foreverTime")..")"
            showColor = G_ColorGreenLine
        elseif showTs > 0 and base.serverTime < showTs then
            showStr = GetTimeForItemStr(showTs - base.serverTime)
            showColor = G_ColorYellow2
        else
            showStr = "("..getlocal("activity_bindcontinueRecharge_over")..")"
            showColor = G_ColorRed
        end

        if index == 1 then
            self.photoTsLb:setString(showStr)
            self.photoTsLb:setColor(showColor)
            self.photoSDesLb:setString(desStr)
            self.photoSDesLb:setColor(desColor)
            self.photoSDesLb:setVisible(true)
        elseif index == 2 then
            self.photoBoxTsLb:setString(showStr)
            self.photoBoxTsLb:setColor(showColor)
            self.photoBoxSDesLb:setString(desStr)
            self.photoBoxSDesLb:setColor(desColor)
            self.photoBoxSDesLb:setVisible(true)
        elseif index == 3 then
            if GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
                self.addTsLb:setString("("..getlocal("foreverTime")..")")
                self.addTsLb:setColor(G_ColorGreenLine)
                self.addSDesLb:setString(getlocal("gmAddDesc"))
            else
                self.addTsLb:setString(showStr)
                self.addTsLb:setColor(showColor)
                self.addSDesLb:setString(desStr)
                self.addSDesLb:setColor(desColor)
                self.addSDesLb:setVisible(true)
            end
        end
        self.selectBeforeSave[index] = showId
    end
    
    local photoSp = playerVoApi:getPhotoContainer(self.selectBeforeSave[1],self.selectBeforeSave[2],self.selectBeforeSave[3],playerVoApi:getUid(),"changePicBgBox.png")
    photoSp:setAnchorPoint(ccp(0.5,0.5))
    photoSp:setScale(photoBg:getContentSize().height/photoSp:getContentSize().height)
    photoSp:setPosition(getCenterPoint(photoBg))
    photoBg:addChild(photoSp,1)
    photoSp:setTag(1)
end

function playerPhotoDialogNew:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.showTable then
            return SizeOfTable(self.showTable)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local spaceY = 15-- 图标间空隙
        local totalH = self.iconSize + spaceY
        local totalSpace = 66--(标题高度46，标题与图标间隔10,背景框底部间隔10）
        totalH = totalH * math.ceil(SizeOfTable(self.showTable[idx+1])/self.singleNum)+totalSpace
        return CCSizeMake(G_SW,totalH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local totalW = G_SW
        local totalNum = 0--总显示数
        local totalColumn = 0--显示列数
        local spaceX,spaceY = 15,15
        if self.selectedTabIndex == 3 then
            spaceX = 30
        end
        local subTitleSpace = 56--56 = 46 + 10（标题高度46，标题与图标间隔20,）
        local cellSpace = 10--背景框底部间隔10
        local totalSpace = subTitleSpace+cellSpace
        local startX,startY,iconX,iconY
        local typeStr

        local totalH = self.iconSize + spaceY
        local oneH = totalH
        

        if self.showTable and self.showTable[idx + 1] then
            totalNum = SizeOfTable(self.showTable[idx + 1])
        end

        if totalNum == nil or totalNum < 1 then
            return cell
        end

        totalColumn = math.ceil(totalNum/self.singleNum)
        totalH = totalH * totalColumn+totalSpace

        startX = (totalW - (self.singleNum * self.iconSize + (self.singleNum - 1) * spaceX))/2 + self.iconSize/2

        startY = totalH - subTitleSpace - self.iconSize/2-15

        local function cellClick( ... )
            -- body
        end

        local titleBkg=G_addSp(cell, ccp(totalW*0.5, totalH-cellSpace), "player_photo_img6.png", {anchorCcp=ccp(0.5,1), childNum=0})

        for i=1,totalNum do
            iconX = startX +((i-1)%self.singleNum) * (self.iconSize + spaceX)
            iconY = startY - (math.ceil(i/self.singleNum) - 1) * (oneH) 
            local function touch1(object,fn,tag)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    PlayEffect(audioCfg.mouseClick)
                    local index = math.floor(tag/1000)
                    local index2 = tag%1000
                    local cfg = self.showTable[index+1][index2]
                    local isLock = playerVoApi:checkIfLockById(cfg.id) -- 是否已经解锁
                    if self.selectedTabIndex ~= 3  or (self.selectedTabIndex  == 3 and isLock == true) then
                        if self.selectedTabIndex == 2 and GM_UidCfg and GM_UidCfg[playerVoApi:getUid()] == 1 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changePlayerAddTip_Gm"),30)
                            do return end
                        end
                        local defaultPic = playerVoApi:getDefaultPic(self.selectedTabIndex + 1)
                        if (self.select[self.selectedTabIndex + 1] and self.select[self.selectedTabIndex + 1][1] ~= cfg.id) or (self.select[self.selectedTabIndex + 1] == nil and cfg.id ~= defaultPic) then
                            --已激活的添加选中状态
                            local isNull = true --是否默认没有
                            if defaultPic then
                            local dCfg = playerVoApi:getPhotoCfgById(defaultPic)
                            if dCfg and dCfg.icon and dCfg.icon ~= "" then
                                isNull = false
                            end
                            end
                            if cfg.id == defaultPic and isNull == true then
                            self.select[self.selectedTabIndex+1] = nil
                            else
                            local limitTs = 0
                            if cfg.prop then
                                limitTs = playerVoApi:getPropServerLimitTs(cfg.id)
                            end
                            --这里过期的直接时间变成-1，就不会走tick中的判断逻辑了
                            if limitTs > 0 and base.serverTime >= limitTs then
                                limitTs = -1
                            end
                            self.select[self.selectedTabIndex+1] = {cfg.id, limitTs}
                            end
                            self:updateBtn()--刷新按钮显示
                            self:updateTitleShow()--刷新当前玩家试穿显示
                            self:resetSelectedBox(cell,tag)--标识玩家的选择
                        end
                    elseif self.selectedTabIndex == 3 and isLock == false then
                        local isNew = playerVoApi:checkIfIsNewByID(cfg.id)
                        if cfg.level ~= nil then
                            local td=smallDialog:new()
                            local tabStr={getlocal("player_photo_schedule",{playerVoApi:getPlayerLevel(),cfg.level}),"\n",getlocal("player_photo_unlockByLevel",{cfg.level})}
                            local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon,isNew,"e")
                            sceneGame:addChild(dialog,self.layerNum+1)
                        elseif cfg.vip ~= nil then
                            local vip = playerVoApi:getVipLevel()
                            
                            local td=smallDialog:new()
                            local tabStr={getlocal("player_photo_schedule",{vip,cfg.vip}),"\n",getlocal("player_photo_unlockByVip",{cfg.vip})}
                            local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon,isNew,"e")
                            sceneGame:addChild(dialog,self.layerNum+1)
                        elseif cfg.prop ~= nil then
                            local item = propCfg[cfg.prop]
                            local itemName = ""
                            if item ~= nil and item.name ~= nil then
                                itemName = getlocal(item.name)
                            end
                            local td=smallDialog:new()
                            local tabStr={getlocal("player_photo_unlockByProp",{itemName})}
                            if item.useGetPic and item.useGetPic.pid then
                                local photoId = item.useGetPic.pid
                                local pName = playerVoApi:getPhotoNameStr(photoId)
                                if pName then
                                    tabStr = {getlocal("player_photo_unlockByProp",{pName})}
                                end
                            end

                            local dialog=td:initPlayerPhotoDetail(self.layerNum+1,tabStr,25,nil,cfg.icon,isNew,"e")
                            sceneGame:addChild(dialog,self.layerNum+1)
                        end
                    end

                end

            end
        
            --背景框
            local icon=LuaCCSprite:createWithSpriteFrameName("player_photo_img2.png",touch1)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setScale(self.iconSize/icon:getContentSize().width)
            icon:setPosition(iconX,iconY)
            icon:setTag(1000 * idx + i)
            cell:addChild(icon,2)

            local cfg = self.showTable[idx + 1][i]
            if cfg.icon then
                if cfg.icon ~= "" then
                    local iconSpPs = getCenterPoint(icon)
                    if cfg.aT then
                        -- playerVoApi:createPhotoOthers({nil,cfg.id},{nil,iconSpPs},nil,1,icon,nil,playerVoApi:getUid(),false)
                        local iconSp = playerVoApi:createPhotoAdd(nil,cfg.id)
                        iconSp:setAnchorPoint(ccp(0.5,0.5))
                        iconSp:setPosition(iconSpPs)
                        icon:addChild(iconSp,1)
                    else
                        -- print(cfg.icon)
                        local iconSp=CCSprite:createWithSpriteFrameName(cfg.icon)
                        iconSp:setAnchorPoint(ccp(0.5,0.5))
                        iconSp:setPosition(iconSpPs)
                        icon:addChild(iconSp,1)
                        
                        if self.selectedTabIndex == 0 then
                            if cfg.particle ~= nil and iconSp then
                                local addParticle = CCParticleSystemQuad:create("public/player/"..cfg.particle..".plist")
                                addParticle:setPositionType(kCCPositionTypeFree)
                                addParticle:setPosition(getCenterPoint(iconSp))
                                local clipper=CCClippingNode:create(CCDrawNode:getAPolygon(CCSizeMake(iconSp:getContentSize().width - 10,iconSp:getContentSize().height - 10),1,1))
                                clipper:setPosition(ccp(5,5))
                                clipper:addChild(addParticle)
                                iconSp:addChild(clipper)
                            end
                            
                            --这里是因为有的头像高度比宽度大
                            iconSp:setScale(icon:getContentSize().height/iconSp:getContentSize().height)
                        elseif self.selectedTabIndex == 3 then
                            local addWorld = GetTTFLabel(getlocal("playerPhoto_e_world"),20)
                            addWorld:setAnchorPoint(ccp(0.5,0.5))
                            addWorld:setPosition(ccp(iconSp:getContentSize().width/2 + 10,iconSp:getContentSize().height/2+2))
                            iconSp:addChild(addWorld)
                        end
                    end
                else
                    local nullLb = GetTTFLabel(getlocal("fight_content_null"),28)
                    nullLb:setAnchorPoint(ccp(0.5,0.5))
                    nullLb:setPosition(getCenterPoint(icon))
                    icon:addChild(nullLb,1)
                end
            end

            local iconBox=CCSprite:createWithSpriteFrameName("changePicBgBox.png")
            iconBox:setAnchorPoint(ccp(0.5,0.5))
            iconBox:setScale(icon:getContentSize().width/iconBox:getContentSize().width)
            iconBox:setPosition(getCenterPoint(icon))
            icon:addChild(iconBox,2)

            local isNew = playerVoApi:checkIfIsNewByID(cfg.id)
            if isNew == true then
                local newIcon=CCSprite:createWithSpriteFrameName("changePic_new.png")
                newIcon:setAnchorPoint(ccp(0.5,0.5))
                newIcon:setScale(0.5)
                newIcon:setRotation(20)
                newIcon:setPosition(ccp(icon:getContentSize().width - 35,icon:getContentSize().height - 20))
                icon:addChild(newIcon,3)
            end



            local isLock = playerVoApi:checkIfLockById(cfg.id)
            local showCD = false
            if isLock == false then
                local function tmpFunc()
                
                end
                local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                maskSp:setOpacity(180)
                maskSp:setContentSize(icon:getContentSize())
                maskSp:setAnchorPoint(ccp(0,1))
                maskSp:setPosition(ccp(0,icon:getContentSize().height))
                icon:addChild(maskSp,4)
            else
                local limitTs = playerVoApi:getPropServerLimitTs(cfg.id)

                if limitTs > 0 and limitTs > base.serverTime then
                    local cdIcon=LuaCCScale9Sprite:createWithSpriteFrameName("changePic_timeBg.png",CCRect(49, 12, 2, 1),cellClick)
                    cdIcon:setContentSize(CCSizeMake(self.iconSize, self.iconSize * 0.3))
                    cdIcon:setAnchorPoint(ccp(0.5,0))
                    cdIcon:setPosition(iconX,iconY - self.iconSize/2)
                    cell:addChild(cdIcon,3)

                    local cdLb = GetTTFLabel(GetTimeStr(limitTs-base.serverTime),20)
                    cdIcon:addChild(cdLb)
                    cdLb:setAnchorPoint(ccp(0.5,0.5))
                    cdLb:setPosition(getCenterPoint(cdIcon))
                    cdLb:setColor(G_ColorRed)
                    if self.selectedTabIndex == 0 then
                        cdIcon:setVisible(false)
                        cdLb:setVisible(false)
                    end

                    showCD = true
                    table.insert(self.cdTable,{cdLb,cfg.id})
                end   
            end
        
        

            --显示玩家当前的选择框
            if self.selectBox == nil then
                if self.select[self.selectedTabIndex+1] ~= nil and self.select[self.selectedTabIndex+1][1] == cfg.id then
                    self:resetSelectedBox(cell,1000 * idx + i)
                elseif self.select[self.selectedTabIndex+1] == nil and cfg.id == playerVoApi:getDefaultPic(self.selectedTabIndex+1) then
                    self:resetSelectedBox(cell,1000 * idx + i)
                end
            end

            if typeStr == nil then
                if cfg.old ~= nil then
                    typeStr = getlocal("player_photo_titleByOld")
                elseif cfg.level ~= nil then
                    typeStr = getlocal("player_photo_titleByLevel")
                elseif cfg.vip ~= nil then
                    typeStr = getlocal("player_photo_titleByVip")
                elseif cfg.prop ~= nil then
                    typeStr = getlocal("player_photo_titleByProp")
                end
            end
                
            local showUse = false
            if self.selectedTabIndex == 0 then
                local pic = playerVoApi:getPic()
                if pic == tonumber(RemoveFirstChar(cfg.id)) then
                    showUse = true
                end
            else
                local photoTb,photoTsTb = playerVoApi:getPicOther()
                local useId = photoTb[self.selectedTabIndex]
                if (useId and useId == cfg.id) or (useId == nil and cfg.id == playerVoApi:getDefaultPic(self.selectedTabIndex+1)) then
                    showUse = true
                end
            end

            if showUse == true and showCD == false then
                local useIcon=LuaCCScale9Sprite:createWithSpriteFrameName("changePicUseBg.png",CCRect(49, 12, 2, 1),cellClick)
                useIcon:setContentSize(CCSizeMake(self.iconSize, self.iconSize * 0.3))
                useIcon:setAnchorPoint(ccp(0.5,0))
                useIcon:setPosition(iconX,iconY - self.iconSize/2)
                cell:addChild(useIcon,3)

                local useLb = GetTTFLabel(getlocal("playerPhoto_used"),20)
                useIcon:addChild(useLb)
                useLb:setAnchorPoint(ccp(0.5,0.5))
                useLb:setPosition(getCenterPoint(useIcon))
            end
        end

        if typeStr then
            local typeLabel=GetTTFLabel(typeStr,22)
            typeLabel:setAnchorPoint(ccp(0.5,0.4))
            typeLabel:setPosition(G_getC(titleBkg))
            titleBkg:addChild(typeLabel,2)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    
    end
end

function playerPhotoDialogNew:initRoleTitleLayer()
    if roleTitleVoApi:checkOpen() == false then
        do return end
    end

    if self.roleTitleLayer then
        self.roleTitleLayer:removeFromParentAndCleanup(true)
        self.roleTitleLayer=nil
    end
    self.roleTitleLayer = CCLayer:create()
    local layerH = G_SH-420
    self.roleTitleLayer:setContentSize(CCSizeMake(G_SW, layerH))
    self.roleTitleLayer:setPosition(ccp(-99999, 0))
    self.bgLayer:addChild(self.roleTitleLayer,5)

    -- local roleListCfg = roleTitleVoApi:getCfg("main")
    local roleListCfg =roleTitleVoApi:getRoleTitleList()
    local roleNum = SizeOfTable(roleListCfg)

    if roleNum < 1 then
        G_addWrapLb(self.roleTitleLayer, ccp(G_getW(self.roleTitleLayer)/2, G_getH(self.roleTitleLayer)/2+125), getlocal("warStatue_willOpen"), G_t4, 400, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
        do return end
    end

    local bgSp = G_addScale9Sp(self.roleTitleLayer, ccp(G_SW/2,layerH), "newUI_bkg1.png", CCRect(19,19,2,2), CCSizeMake(G_SW-40, 300), {anchorCcp=ccp(0.5,1),tag=101})

    local lbSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)), "player_photo_img6.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(lbSp, ccp(G_getW(lbSp)/2, G_getH(lbSp)/2), getlocal("player_roleTitleDisplay"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

    local function clickAttHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        roleTitleVoApi:showAllBuff(self.layerNum+1)
    end
    G_addSp(bgSp, ccp(G_getW(bgSp)-35, G_getH(bgSp)-35), "adj_icon_att.png", {layerNum=self.layerNum, callFun=clickAttHandler, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=5})

    local curTid = roleTitleVoApi:getCurTitleId()
    self.roleTitleIdx = curTid or roleTitleVoApi:getDeafaulShowTid()
    self:refreshTitleInfo(self.roleTitleIdx)

    local cellH = 160
    local oneRowNum = 3
    local iconPosXTb = G_getIconSequencePosx(2,190,G_SW/2,oneRowNum)
    local tv
    local flagTb = {}
    self.titleStatusLbTb = {}
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return math.ceil(roleNum / 3)
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(G_SW,cellH)
        elseif fn=="tableCellAtIndex" then

            local cell=CCTableViewCell:new()
            cell:autorelease()

            for i=1,oneRowNum,1 do
                local cellIdx = idx*oneRowNum+i
                local cellCfg = roleListCfg[cellIdx]
                if cellCfg and cellCfg.isShow == 1 then
                    local function clickIconHandler()
                        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)

                            if self.roleTitleIdx ~= cellCfg.id then
                                if G_isNull(flagTb[self.roleTitleIdx]) == false then
                                    flagTb[self.roleTitleIdx]:setVisible(false)
                                end
                                self.roleTitleIdx = cellCfg.id
                                if G_isNull(flagTb[self.roleTitleIdx]) == false then
                                    flagTb[self.roleTitleIdx]:setVisible(true)
                                end
                                self:refreshTitleInfo(self.roleTitleIdx)
                                self:updateBtn()
                            end
                        end
                    end

                    local iconBgSp = G_addSp(cell, ccp(iconPosXTb[i], cellH/2), "player_photo_img2.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=clickIconHandler})
                    
                    local flagBgSp = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2, G_getH(iconBgSp)/2),cellCfg.icon, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    local oy = 18 
                    if cellCfg.id == 8 then
                        oy = 22
                    end
                    local nameLb = G_addWrapLb(flagBgSp, ccp(G_getW(flagBgSp)/2, G_getH(flagBgSp) - oy), getlocal(cellCfg.name), G_getLS(20,18), 100, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,237,99),lbType="center",lbTypeV="center",childNum=1})
                    if cellCfg.id == 4 then
                        nameLb:setPositionY(G_getH(flagBgSp) - 23)
                    elseif cellCfg.id == 5 or cellCfg.id == 6 or cellCfg.id == 7 then
                        nameLb:setPositionY(20)
                    end
                    local curFlagSp = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2, G_getH(iconBgSp)/2), "newUI_select3.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10, scale=150/78, tag=11})
                    curFlagSp:setVisible(self.roleTitleIdx == cellCfg.id)
                    flagTb[cellCfg.id] = curFlagSp

                    if roleTitleVoApi:getCurTitleId() == cellCfg.id then
                        G_addSp(iconBgSp, ccp(G_getW(iconBgSp)-25, G_getH(iconBgSp)-25), "newUI_select1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
                    end

                    local status,leftTime = roleTitleVoApi:getTitleStatus(cellCfg.id)
                    if status == 1 then
                        local lbBg = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2, 3), "roleTitle_bg2.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
                        local statusStr = GetTimeStrForFleetSlot(leftTime)
                        local statusLb = G_addWrapLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg)/2), statusStr, G_getLS(20,16), G_getW(lbBg), {anchorCcp=ccp(0.5,0.5),tag=37,lbType="center",lbTypeV="center",childNum=1})
                        if status == 1 then
                            self.titleStatusLbTb[tostring(cellCfg.id)] = statusLb
                        end
                    elseif status == 0 then
                    else
                        G_addScale9Sp(iconBgSp, getCenterPoint(iconBgSp), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(iconBgSp), G_getH(iconBgSp)), {anchorCcp=ccp(0.5,0.5),opacity=150} )
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local tvY = 125
    local hd=LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,layerH-G_getH(bgSp)-5-tvY),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(0,tvY)
    tv:setMaxDisToBottomOrTop(50)
    self.roleTitleLayer:addChild(tv)
    self.tv3 = tv
end

function playerPhotoDialogNew:refreshTitleInfo(tid)
    if roleTitleVoApi:checkOpen() == false then
        do return end
    end

    if G_isNull(self.roleTitleLayer) == true then
        do return end
    end

    if tid == nil then
        do return end
    end

    local bgSp = tolua.cast(self.roleTitleLayer:getChildByTag(101), "LuaCCScale9Sprite")

    local curNode = tolua.cast(bgSp:getChildByTag(12), "CCNode")
    if curNode then
        curNode:removeFromParentAndCleanup(true)
        curNode = nil
    end

    curNode = CCNode:create()
    curNode:setTag(12)
    bgSp:addChild(curNode)

    local titleBgSp = G_addSp(curNode, ccp(G_getW(bgSp)/2, G_getH(bgSp)-43), "roleTitle_bg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    roleTitleVoApi:addTitleForPlayerInfo(titleBgSp, tid)

    local posX = 33
    local posY = G_getPy(titleBgSp) - G_getH(titleBgSp) - 10
    for i=1,2,1 do
        local subBgSp = G_addSp(curNode, ccp(posX, posY-(i-1)*73), "newUI_taskTitleBg.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
        
        local titleStr = i == 1 and getlocal("baseSkin_att_use") or getlocal("baseSkin_att_own")
        local titleLb = G_addLb(subBgSp, ccp(15, G_getH(subBgSp)/2), titleStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5),fColor=ccc3(190,202,219)})
        if i ==2 and roleTitleVoApi:getTitleStatus(tid) == 1 then
            G_addLb(subBgSp, ccp(G_getPx(titleLb)+G_getW(titleLb)+5, G_getPy(titleLb)), getlocal("ac_zjdz_lab5",{getlocal("not_effect")}), G_getLS(20,16), {anchorCcp=ccp(0,0.5),fColor=G_ColorRedFlower})
        end

        local attTb = i == 1 and superEquipVoApi:getEquipAttUpForShow(roleTitleVoApi:getUseAttTb(tid)) or superEquipVoApi:getEquipAttUpForShow(roleTitleVoApi:getOwnAttTb(tid))
        
        for k, v in pairs(attTb) do
            local x = k % 2 == 1 and posX+15 or (G_SW-40)/2
            local nameLb = G_addLb(curNode, ccp(x, G_getPy(subBgSp)-G_getH(subBgSp)-5), getlocal("property_"..v[1]), G_getLS(20,16), {anchorCcp=ccp(0,1)})
            G_addLb(curNode, ccp(G_getPx(nameLb)+G_getW(nameLb)+5, G_getPy(nameLb)-G_getH(nameLb)/2), "+"..G_getPropertyValueStr(v[1], v[2]), G_getLS(20,16), {anchorCcp=ccp(0,0.5), fColor=ccc3(255,237,99)})
        end
    end
end

function playerPhotoDialogNew:addRoleImage(parent, iid, bw, bh)
    local playerPic="armyUniform_image_"..iid.. ".png"
    local img=G_addSp2(parent, ccp(bw*0.5, bh), playerPic, {anchorCcp=ccp(0.5,1), childNum=1})
    if iid=="i6" then
        img:setPosition(bw*0.5-60, bh+60)
    elseif iid == "i7" then
        img:setPositionX(bw*0.5-60)
    elseif iid == "i15" then
        img:setPositionY(bh-40)
        img:setScale(0.8)
    elseif iid == "i16" then
        img:setPositionY(bh+40)
        G_addOneEff(img, ccp(G_getW(img)/2, G_getH(img)/2+100), 9, "armyUnformEff_"..(iid).."_", {isblend=false, startIdx=0, scale=2, delay=0.1, childNum=1})
    elseif iid=="i19" then
        img:setPositionY(bh+160)
    end
end

function playerPhotoDialogNew:initCardLayer()  
    if playerVoApi:checkCardOpen() == false then
        do return end
    end

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
        self.comboBoxBtn = nil
    end

    self.tickUseCdLb = nil

    if self.playerCardLayer then
        self.playerCardLayer:removeFromParentAndCleanup(true)
        self.playerCardLayer=nil
    end
    self.playerCardLayer = CCLayer:create()
    local layerW = G_SW
    local layerH = G_SH
    self.playerCardLayer:setContentSize(CCSizeMake(layerW, layerH))
    self.playerCardLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.playerCardLayer, 8)


    local bw=G_SW
    local bh=layerH-420

    local usingCard = playerVoApi:getUsingCard() -- 名片
    if usingCard == nil then
        self.selectCard = self.selectCard or "c1"
    else
        self.selectCard = self.selectCard or usingCard
    end

    local defImageId=self:getDefID()
    local imageList = armyUniformVoApi:getImageList()
    local infoData = imageList[defImageId]
    self:addRoleImage(self.playerCardLayer, infoData.iid, bw, bh) -- 人物形象

    local propBg = G_addSp(self.playerCardLayer, ccp(0,0), "player_photo_img1.png", {anchorCcp=ccp(0,0), childNum=1})
    if self.titleBg then
        G_changeSprite(self.titleBg,"player_card_title.png")
    end
    
    playerVoApi:addCardSp(self.playerCardLayer, self.selectCard, nil, {isShow=true, isBig=true, childNum=0, pos=ccp(layerW/2, layerH - 285), anchorPoint=ccp(0.5, 1)})

    -- 名片属性  -- 
    local cardCfg = playerVoApi:getBusinessCardCfg(self.selectCard)
    local attrTb=cardCfg.attr or {}
    local attrLen=#attrTb
    if attrLen>0 then
        local sxBkg=G_addScale9Sp(self.playerCardLayer, ccp(G_SW-10, bh), "player_photo_img3.png", CCRect(108, 70, 2, 2), CCSizeMake(216, 140), {anchorCcp=ccp(1,1), childNum=1} )
        local sxBtn

        local function showSXInfo()
            if self.showCardAttFlag==true then
                sxBkg:setVisible(false)
                self.showCardAttFlag = false
                sxBtn:setScaleY(-1)
            else
                sxBkg:setVisible(true)
                self.showCardAttFlag = true
                sxBtn:setScaleY(1)
            end
    
            -- sxBtn:setPosition(30, attY)
        end
        sxBkg:setVisible(self.showCardAttFlag)
        sxBtn =G_addSp(self.playerCardLayer, ccp(G_SW-40, bh), "build_skin_ui_skin_btn.png", {anchorCcp=ccp(0.5,0.5), childNum=2, layerNum=self.layerNum, touchNum=3, callFun=showSXInfo})
        sxBtn:setScaleY(self.showCardAttFlag == true and 1 or -1)
        
        local titelLb=G_addLb(sxBkg, ccp(G_getW(sxBkg)*0.5, G_getH(sxBkg)-15), getlocal("player_army_attr"), 18, {anchorCcp=ccp(0.5,0.5)})


        attrLen=#attrTb
        sxBkg:setContentSize(CCSizeMake(216, 140+(attrLen-2)*45))
        titelLb:setPositionY(G_getH(sxBkg)-15)
        
        for i=1,attrLen do
            local cfg=vipVoApi:getSVIPCfg("businessCardAttr")[attrTb[i]]
            local name=getlocal("ship_name"..cfg.shipType).." "..getlocal("property_"..cfg.attr)
            G_addWrapLb(sxBkg, ccp(5, G_getH(sxBkg)-60-45*(i-1)), name, G_getLS(18,16), 150, {anchorCcp=ccp(0,0.5)})
            local value=math.abs(cfg.value)<1 and (cfg.value*100).."%" or cfg.value
            local valueStr=cfg.value>0 and "+"..value or value
            G_addLb(sxBkg, ccp(160, G_getH(sxBkg)-60-45*(i-1)), valueStr, 20, {anchorCcp=ccp(0,0.5), fColor=cfg.value<0 and G_ColorRed or G_ColorGreenNew})
        end
    end

    -- 名片列表
    local cl = playerVoApi:filterCardList()
    local iconBkg=G_addScale9Sp(self.playerCardLayer, ccp(0, 125), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 90), {anchorCcp=ccp(0,0)} )
    local function callBack(...)
        return self:eventHandler4(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv4=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW,90),nil)
    self.tv4:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv4:setAnchorPoint(ccp(0,0))
    self.tv4:setPosition(ccp(0,0))
    iconBkg:addChild(self.tv4)
    self.tv4:setMaxDisToBottomOrTop(120)

    if self.tv4recordPoint then
        self.tv4:recoverToRecordPoint(self.tv4recordPoint)
    end

    -- 当前没解锁的
    local cd = playerVoApi:getCardStatus(self.selectCard)
    local nameList, idList, propTb = playerVoApi:getCardPropList(self.selectCard)

    local function useCard(noClose)
        local cdTemp = playerVoApi:getCardStatus(self.selectCard)
        if cdTemp and cdTemp > 0 and base.serverTime < cdTemp then
            local function afterUsedCall(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.userinfo then
                        base:cancleWait()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)

                        if noClose == true then
                            self:initCardLayer()
                        else
                            self:close()
                        end
                    end
                end
            end
            base:setWait()
            socketHelper:changePlayerPhoto(self.select[1] and self.select[1][1] or playerVoApi:getDefaultPic(1),afterUsedCall,self.select[2] and self.select[2][1] or "",self.select[3] and self.select[3][1] or "",nil,self.selectCard)
        else -- 过期了

        end

        
    end

    -- 使用道具按钮
    local function useProp()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 道具不够
        local propId = propTb[self.selectCardProp]
        local pid = tonumber(RemoveFirstChar(propId))
        local ownNum = bagVoApi:getItemNumId(pid)
        if ownNum > 0 then            
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                        -- if sData.data.userairship then
                        --     self:initData(sData.data.userairship)
                        -- end

                        if propCfg[propId].useGetPic ~= nil and (sData.data.picstore or sData.data.picstore2) then
                            playerVoApi:resetPicList(sData.data.picstore,sData.data.picstore2)
                        end

                        -- self:initCardLayer()

                        -- 使用名片
                        useCard(true)
                    end
                end
            end
            socketHelper:useProc(pid,nil,callbackUseProc)
        else
            G_showTipsDialog(getlocal("ac_wxtm_lb3"))
        end
    end

    if cd == nil or (cd > 0 and base.serverTime > cd) or usingCard == self.selectCard then -- 没解锁或者有效期到了
        self.cardPropBg = G_addSp(self.playerCardLayer, ccp(0,0), "player_photo_img1.png", {anchorCcp=ccp(0,0), childNum=2})
        -- 下拉条
        local dropDownBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png", CCRect(50, 17, 2, 2), function()end)
        dropDownBg:setContentSize(CCSize(340, 80))
        dropDownBg:setAnchorPoint(ccp(0.5, 1))
        dropDownBg:setPosition(220, G_getH(self.cardPropBg))
        dropDownBg:setOpacity(0)
        self.cardPropBg:addChild(dropDownBg, 2)

        local lvW = 340
        local function selectHandler(selectIdx)
            self.selectCardProp = selectIdx
            -- self:updateUI()
        end
        local listParams = {showProNum = 2, pos = {G_getW(dropDownBg)/2 - lvW/2, 0}, parent = dropDownBg}
        listParams.picName = {"comboBox_blackBg.png", "comboBox_flag.png", "comboBox_flag.png"}
        self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, self.selectCardProp, idList, lvW, nil, nil, 2, listParams)

        G_addBtn(self.cardPropBg, self.layerNum, ccp(G_getW(self.cardPropBg)-110,62), getlocal("use"), "newUI_btn4.png", "newUI_btn4.png", useProp, {anchorCcp=ccp(0.5,0.5)})

        -- if self.tickUseCdLb then
        --     self.tickUseCdLb:setPositionY(G_getH(propBg)/2 - 40)
        -- end
    else -- 切换名片
        local cdStr = ""
        if cd > 0 then
            cdStr = getlocal("baseSkin_useCd",{G_getCountdownTimeStr(cd - base.serverTime)})
        end
        local useCdLb = G_addLb(propBg, ccp(210, G_getH(propBg)/2), cdStr, G_getLS(G_t5,14), {anchorCcp=ccp(0.5, 0.5)})
        self.tickUseCdLb = useCdLb

        G_addBtn(self.playerCardLayer, self.layerNum, ccp(G_SW-110,62), getlocal("warAirShip_fight_btn_qh"), "newUI_btn4.png", "newUI_btn4.png", useCard, {anchorCcp=ccp(0.5,0.5)})
    end
end

-- 名片
function playerPhotoDialogNew:eventHandler4(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local cardList = playerVoApi:filterCardList()
        return #cardList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(105, 90)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function selectFun(a,b,tag)
            if self.tv4:getScrollEnable()==true and self.tv4:getIsScrolled()==false then
                self.selectCard="c"..tag
                self.tv4recordPoint=self.tv4:getRecordPoint()
                self:initCardLayer()
            end
        end

        local cw=90
        local ch=90
        local cardList = playerVoApi:filterCardList()
        local info=cardList[idx+1]
        local  q = info.quality or 5
        local cardTag = tonumber(string.sub(info.id, 2, 2))
        local bkg=G_addSp(cell, ccp(cw*0.5+10, ch*0.5), G_iconBkg_new_tb[q], {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=selectFun, tag=idx+1})
        bkg:setScale(80/G_getW(bkg))
        local icon=G_addSp(bkg, G_getC(bkg), info.icon, {anchorCcp=ccp(0.5,0.5)})
        -- icon:setScale(80/G_getH(icon)) 

        local cardKey = "c"..idx+1
        if self.selectCard==cardKey then
            G_addSp(cell, ccp(cw*0.5+10, ch*0.5), "player_photo_select.png", {anchorCcp=ccp(0.5,0.5)})
        end

        -- 使用中的
        local usingCard = playerVoApi:getUsingCard() -- 名片
        if usingCard == cardKey then
            -- local usingBg = G_addSp(icon, ccp(G_getW(icon)/2, G_getH(icon)), "newUI_label_blackBg1.png", {anchorCcp=ccp(0.5,1)})
            -- G_addLb(usingBg, getCenterPoint(usingBg), getlocal("playerPhoto_used"), 18, {anchorCcp=ccp(0.5,0.5)})
        end

        local cdStr = getlocal("task_tab3_fb_lab5")
        local cd = playerVoApi:getCardStatus(cardKey)
        if cd and (cd > 0 and base.serverTime <= cd) then
            cdStr = GetTimeStrForFleetSlot(cd - base.serverTime)
        end
        local cdBg = G_addSp(icon, ccp(G_getW(icon)/2, G_getH(icon)), "newUI_label_blackBg1.png", {anchorCcp=ccp(0.5,1)})
        local cdLb = G_addLb(cdBg, getCenterPoint(cdBg), cdStr, 18, {anchorCcp=ccp(0.5,0.5)})
        self.cardCdLbTb[cardKey] = cdLb

        if info.isNew then
            G_addSp(cell, ccp(G_getPx(bkg)+cw*0.5+5, G_getPy(bkg)+ch*0.5), "player_photo_new.png", {anchorCcp=ccp(1,1)})
        end

        -- local isUnlockTmp = false
        -- if isUnlockTmp==false then
        --     G_addScale9Sp(cell, ccp(cw*0.5+10, ch*0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(cw,ch), {anchorCcp=ccp(0.5,0.5), childNum=5} )
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    
    end
end

function playerPhotoDialogNew:tick()
    if self.select ~= nil then
        local expireFlag = {0,0,0,0} -- 标识是否有过期,值代表过期项
        for k,v in pairs(self.select) do
            if v then
                local limitTs = v[2]
                if limitTs > 0 then
                    if base.serverTime >= limitTs then
                        self.select[k][2]=-1
                        expireFlag[k] = 1
                    else
                        if k == 1 then
                            self.photoTsLb:setString(GetTimeForItemStr(limitTs - base.serverTime))
                        elseif k == 2 then
                            self.photoBoxTsLb:setString(GetTimeForItemStr(limitTs - base.serverTime))
                        elseif k == 3 then
                            self.addTsLb:setString(GetTimeForItemStr(limitTs - base.serverTime))
                        end
                    end
                end
            end
        end
        if self.cdTable and (expireFlag[self.selectedTabIndex + 1] == nil or expireFlag[self.selectedTabIndex + 1] ~= 1) then
            for k,v in pairs(self.cdTable) do
                if v then
                    local limitTs = playerVoApi:getPropServerLimitTs(v[2])
                    if limitTs > 0 and limitTs > base.serverTime then
                        local cdLb = tolua.cast(v[1],"CCLabelTTF")
                        cdLb:setString(GetTimeStr(limitTs-base.serverTime))
                    else
                        expireFlag[self.selectedTabIndex + 1] = 1
                        break
                    end
                end
            end
        end
        
        local isChanged = false
        for k,v in pairs(expireFlag) do
            if k and v and v == 1 then
                self:updateTitleShow(k)
                if k == self.selectedTabIndex + 1 then
                    if self.selectBox ~= nil then
                        self.selectBox:stopAllActions()
                        self.selectBox:removeFromParentAndCleanup(true)
                        self.selectBox = nil
                    end
                    self.cdTable = {}
                    if self.tv then
                        local recordPoint = self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end
                end
                isChanged = true
            end
        end

        if isChanged == true then
            self:updateBtn()--刷新按钮显示
        end
    end

    if roleTitleVoApi:checkOpen() == true then
        -- 过期的称号 移除倒计时 
        if self.titleStatusLbTb then
            for k, v in pairs(self.titleStatusLbTb) do
                if G_isNull(v) == false then
                    local tid = tonumber(k)
                    local status,leftTime = roleTitleVoApi:getTitleStatus(tid)
                    if status ~= 1 then
                        local parentSp = tolua.cast(v:getParent(), "CCSprite")
                        if parentSp then
                            parentSp:removeFromParentAndCleanup(true)
                            parentSp = nil
                        end
                    else
                        v:setString(GetTimeStrForFleetSlot(leftTime))
                    end
                end
            end
        end
    end

    -- 名片cd刷新
    if playerVoApi:checkCardOpen() and self.selectCard and self.tickUseCdLb then
        local statusCd = playerVoApi:getCardStatus(self.selectCard)
        if statusCd and statusCd > 0 and base.serverTime <= statusCd then
            self.tickUseCdLb:setString(getlocal("baseSkin_useCd",{G_getCountdownTimeStr(statusCd - base.serverTime)}))
        else
            self.tickUseCdLb = nil
            --cd 时间到
            self:initCardLayer()
        end
    end

    if self.selectedTabIndex == 6 then
        for cardKey, v in pairs(self.cardCdLbTb) do
            local cdStr = getlocal("task_tab3_fb_lab5")
            local cd = playerVoApi:getCardStatus(cardKey)
            if cd and (cd > 0 and base.serverTime <= cd) then
                cdStr = GetTimeStrForFleetSlot(cd - base.serverTime)
            end
            local cdLb = tolua.cast(v, "CCLabelTTF")
            if cdLb then
                cdLb:setString(cdStr)
            end
        end
    end
end

function playerPhotoDialogNew:showCompleted()
    G_hideAllCommonDialog(self)
end

function playerPhotoDialogNew:dispose()
    if self.closeCallBack then
        self.closeCallBack()
    end

    G_displayAllCommonDialog()

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
    end
    
    self.titleBg = nil
    self.photoTsLb = nil
    self.photoSDesLb = nil

    self.photoBoxTsLb = nil
    self.photoBoxSDesLb = nil

    self.addTsLb = nil
    self.addSDesLb = nil

    self.tv = nil -- 页面上下的滚动区域

    self.showTable=nil
    self.cdTable = nil

    self.selectBeforeSave = nil

    self.iconSize = nil--每个图标的大小
    self.singleNum =  nil--每行个数

    self.select = nil -- 选中的头像
    if self.selectBox then
        self.selectBox:stopAllActions()
        self.selectBox = nil -- 选中框
    end
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons1.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons2.png")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/speedUpProp/speedUpPropUiImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/speedUpProp/speedUpPropUiImage.pvr.ccz")
        
    G_rp("public/player/playerPhotoChange")
    G_rp("public/player/playerPhotoChange2")
    G_rp("boatImage/pressedPkg/newUI_image/newAllianceImage")
    G_rp("public/player/armyUniformEff")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhoto_titleBg.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")

    G_rp("public/buildSkinUI")
end