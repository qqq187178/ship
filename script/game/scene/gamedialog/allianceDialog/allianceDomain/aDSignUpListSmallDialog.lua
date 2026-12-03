-- 公海争夺战 报名列表
aDSignUpListSmallDialog=smallDialog:new()
function aDSignUpListSmallDialog:new(loadPlist)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 750
    nc.loadPlist = loadPlist

    if loadPlist==true then
        G_ap("public/allianceDomain/allianceDomainImage2")
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    return nc
end

function aDSignUpListSmallDialog:init(layerNum,parent)

    self.layerNum=layerNum
    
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_war_sign_alliance"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local signUpList = allianceDomainVoApi:getSignUpListOld()

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-65-50))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    dialogBg:addChild(blackBg)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/ad_battle_list_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(topBg)

    local descBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    descBgSp:setContentSize(CCSizeMake(topBg:getContentSize().width-50,topBg:getContentSize().height-50))
    descBgSp:setAnchorPoint(ccp(0,0.5))
    descBgSp:setPosition(25,topBg:getContentSize().height/2)
    topBg:addChild(descBgSp,2)

    local warStatus,warLeftTime = allianceDomainVoApi:getDomainWarStatus()
    self.dateLb = GetTTFLabelWrap(getlocal("allianceDomain_war_status_"..warStatus)..": "..GetTimeStrForFleetSlot(warLeftTime),fontSize+2,CCSizeMake(descBgSp:getContentSize().width-30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
    self.dateLb:setAnchorPoint(ccp(0,1))
    self.dateLb:setPosition(18,descBgSp:getContentSize().height-15)
    if warStatus==2 then
        self.dateLb:setColor(ccc3(249,78,65))
    else
        self.dateLb:setColor(ccc3(243,209,92))
    end
    descBgSp:addChild(self.dateLb)

    local descStr = getlocal("allianceDomain_war_battle_list_info",{((allianceDomainWar.battleBuff*100).."%%"),(((1-allianceDomainWar.saveValue)*100).."%%"),((allianceDomainWar.saveValue*100).."%%")})
    -- 提示文字
    local descLbTv=G_LabelTableView(CCSizeMake(descBgSp:getContentSize().width-30,descBgSp:getContentSize().height-30-self.dateLb:getContentSize().height-5),descStr,fontSize,kCCTextAlignmentLeft,G_ColorServerLocalBlue)
    descLbTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    descLbTv:setAnchorPoint(ccp(0,0))
    descLbTv:setPosition(18,15)
    descBgSp:addChild(descLbTv)

    local headStr = {getlocal("allianceDomain_war_mem_idx"),"",getlocal("alliance_list_scene_alliance_name"),getlocal("alliance_list_scene_operator")}
    local headPosX = {45,115,240,445}
    for k,v in pairs(headStr) do
        local headTitleLb = GetTTFLabelWrap(v,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        headTitleLb:setAnchorPoint(ccp(0.5,1))
        headTitleLb:setPosition(headPosX[k],blackBg:getContentSize().height-topBg:getContentSize().height-10)
        headTitleLb:setColor(ccc3(140,221,255))
        blackBg:addChild(headTitleLb,2)
    end

    local cellWidth = self.dialogWidth 
    local cellHeight = 60
    local cellNum = SizeOfTable(signUpList)
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local signUpVo = signUpList[idx+1]
            if signUpVo then
                
                local indexLb = GetTTFLabelWrap(idx+1,fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                indexLb:setAnchorPoint(ccp(0.5,0.5))
                indexLb:setPosition(headPosX[1],cellHeight/2)
                cell:addChild(indexLb)

                if allianceDomainVoApi:checkSignUpAllianceIsLoseByName(signUpVo[4])==true then
                    local deadSp = CCSprite:createWithSpriteFrameName("ad_battle_list_dead.png")
                    deadSp:setAnchorPoint(ccp(0.5,0.5))
                    deadSp:setPosition(headPosX[2],cellHeight/2)
                    cell:addChild(deadSp)
                end

                local nameLb = GetTTFLabelWrap(signUpVo[4],fontSize,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(headPosX[3],cellHeight/2)
                cell:addChild(nameLb)

                local allianceData = allianceDomainVoApi:getSignUpAllianceDataByName(signUpVo[4])
                if allianceData and allianceData.x and allianceData.y then
                    local function goToFunc()
                        PlayEffect(audioCfg.mouseClick)
                        self:close()
                        G_closeAllCommonDialog()
                        allianceDomainVoApi:createHandler(allianceData.x,allianceData.y)
                    end
                    local goToItem=GetButtonItem("aD_small_btn.png","aD_small_btn_down.png","aD_small_btn_down.png",goToFunc,nil,getlocal("activity_heartOfIron_goto"),22)
                    goToItem:setAnchorPoint(ccp(0.5,0.5))
                    goToItem:setPosition(headPosX[4],cellHeight/2)

                    local goToMenu=CCMenu:createWithItem(goToItem)
                    goToMenu:setTouchPriority(-(layerNum-1)*20-3)
                    goToMenu:setPosition(0,0)
                    cell:addChild(goToMenu)
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth,blackBg:getContentSize().height-10-40-topBg:getContentSize().height),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,50))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(listTv)

    if self.loadPlist==true then
        local function showPointHandler()
            local nowPointLb = GetTTFLabelWrap(getlocal("allianceDomain_war_point_now",{allianceDomainVoApi:getDomainWarPersonPoint()}),fontSize,CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nowPointLb:setAnchorPoint(ccp(0,0.5))
            nowPointLb:setPosition(25,33)
            dialogBg:addChild(nowPointLb)
        end
        allianceDomainVoApi:showAllianceDomainActivityDialog(layerNum+1,showPointHandler)
    end

    if cellNum<=0 then
        local noRankLb = GetTTFLabelWrap(getlocal("allianceDomain_war_no_sign"),fontSize+2,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(self.dialogWidth/2,5+(blackBg:getContentSize().height-10-40-topBg:getContentSize().height)/2)
        blackBg:addChild(noRankLb)
    end

    local function rankHandler( ... )
        PlayEffect(audioCfg.mouseClick)
        allianceDomainVoApi:showAllianceDomainRankDialog(layerNum+1)
    end
    local rankItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rankHandler,nil,getlocal("mainRank"),25)
    rankItem:setAnchorPoint(ccp(0.5,0.5))
    rankItem:setScale(0.7)
    rankItem:setPosition(ccp(self.dialogWidth-90,33))

    local btnMenu=CCMenu:createWithItem(rankItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    base:addNeedRefresh(self)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function aDSignUpListSmallDialog:tick()
    if self.dateLb then
        local warStatus,warLeftTime = allianceDomainVoApi:getDomainWarStatus()
        self.dateLb:setString(getlocal("allianceDomain_war_status_"..warStatus)..": "..GetTimeStrForFleetSlot(warLeftTime))
        if warStatus==2 then
            self.dateLb:setColor(ccc3(249,78,65))
        else
            self.dateLb:setColor(ccc3(243,209,92))
        end
    end
end

function aDSignUpListSmallDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.loadPlist==true then
        G_rp("public/allianceDomain/allianceDomainImage2")
    end
    self.loadPlist = nil
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneImage.pvr.ccz")
end




