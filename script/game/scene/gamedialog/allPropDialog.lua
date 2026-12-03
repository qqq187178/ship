allPropDialog=commonDialog:new()

function allPropDialog:new(layerNum,initShopNum,shopType,shopSubTab,callBack1)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=layerNum
    nc.useSubTabNum = shopSubTab or 1--当前选中的商店的子标签
    nc.curShopNum = initShopNum -- 当前选中的商店的数字标识
    nc.curShopType = shopType -- 当前选中的商店类型（"gems" 钻石商店）
    nc.tv         = nil
    nc.rTv            = nil
    nc.rTvCellTb      = nil
    nc.shopNum        = nil-- 商店类集合数量
    nc.shopNameTb     = {} -- 商店类集合
    -- nc.unTouchBtnSpTb = {}
    nc.shopBtnSpTb    = {}--商店类图标集合
    nc.shopShowNameTb = {}--商店类名字集合
    nc.callBack1 = callBack1
    nc.subLbBgTb     = {}--子页签未选中按钮集合
    nc.subTabBgDown  = nil--子页签选中按钮图片
    nc.subLbStrTb    = {}--子页签按钮文本框集合
    nc.curSubTabLbTb = {}--子页签按钮文字/图片名字集合
    nc.subIconTb     = {}--子页签按钮图标集合
    nc.tagOffset     = 518 --军团商店使用
    nc.featTagOffset = 518
    nc.countdown     = nil--3个倒计时间戳
    nc.countdown2    = nil
    nc.countdown3    = nil
    nc.cutOver = false
    nc.diffIsToday   = true
    nc.diffCallbackNum = 0
    nc.chooseLshopBgTb = {}--商店类图标选中状态块集合
    --目前只有商品类初始请求一次或某页签初始加载一次的情况
    nc.needSocket = {army={false,true,true},drill=true,expe=true,diff=true,race=true,alien=true,stone=true}--切签限制后台请求，只能请求一次
    nc.sTimeTb    = {drill=0} -- 个别商店
    nc.rTopIconAndLbTb = nil--右上商店消耗道具图标和当前数量文本集合
    nc.maxShowIconNums = 4
    nc.seLastShowTime = 0--超级装备商店上次打开时间
    nc.exchangeBtnLbSize=G_getLS(20,16)
    nc.exchangeBtnScale=1
    nc.exchangeBtnDiffX=37
    nc.exchangeBtnDiffY=35
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/moreBtnImage.plist")
    
    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")

    spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    --"race"夺海奇兵
    --需要联赛币
    G_ap("public/killRace/killRaceImage")

    G_ap("boatImage/mainUi/activity/acMonthlysign")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
    --"stone"
    --需要美女
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")

    spriteController:addPlist("public/bestMixer/bestMixerImage.plist")
    spriteController:addTexture("public/bestMixer/bestMixerImage.pvr.ccz")


    spriteController:addPlist("public/championshipWar/champImages.plist")
    spriteController:addTexture("public/championshipWar/champImages.png")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end
function allPropDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/moreBtnImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/moreBtnImage.pvr.ccz")
    
    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz")

    spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")

    G_rp("public/killRace/killRaceImage")

    G_rp("boatImage/mainUi/activity/acMonthlysign")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")

    spriteController:removePlist("public/bestMixer/bestMixerImage.plist")
    spriteController:removeTexture("public/bestMixer/bestMixerImage.pvr.ccz")

    spriteController:removePlist("public/championshipWar/champImages.plist")
    spriteController:removeTexture("public/championshipWar/champImages.png")

    if self and self.callBack1 then
        self.callBack1()
    end
    self:removeListener(self.curShopType,self.useSubTabNum)
    self.useSubTabNum   = nil
    self.layerNum       = nil
    self.curShopNum     = nil
    self.curShopType    = nil
    self.tv         = nil
    self.rTv            = nil
    self.rTvCellTb      = nil
    self.shopNum        = nil
    self.shopNameTb     = nil
    -- self.unTouchBtnSpTb = nil
    self.shopBtnSpTb    = nil
    self.shopShowNameTb = nil
    self.subLbBgTb      = nil
    self.subTabBgDown   = nil
    self.subLbStrTb     = nil
    self.curSubTabLbTb  = nil
    self.subIconTb      = nil
    self.tagOffset      = nil
    self.featTagOffset  = nil
    self.countdown      = nil
    self.countdown2     = nil
    self.diffIsToday    = true
    self.diffCallbackNum = 0
    self.cutOver         = false
    self.chooseLshopBgTb = nil
    self.needSocket      = {}
    self.sTimeTb         = {}
    self.rTopIconAndLbTb = nil
    self.maxShowIconNums = nil
    self.seLastShowTime = 0
    if allShopSmalDiaChooseUsed then
        allShopSmalDiaChooseUsed:close()
    end
end
function allPropDialog:addListener(selectShop,curSubTab )
    if selectShop == "gems" then
        local function onPayment(event,data)
            self:curSubTabInfo(selectShop,self.useSubTabNum)
        end
        self.refreshListener=onPayment
        eventDispatcher:addEventListener("user.pay",onPayment)
    elseif selectShop == "feat" then
        local function featRefreshListener(event,data)
            self:featRefresh(data)
        end
        self.refreshListener=featRefreshListener
        eventDispatcher:addEventListener("rpShop.refresh",featRefreshListener)
    elseif selectShop == "alien" then
        local function calSelfSubInfo(selectShop,chooseSuTabNum)
            if self and self.curSubTabInfo then
                self:curSubTabInfo(selectShop,chooseSuTabNum)
            end
        end
        local function refreshListener(event,data)
            allShopVoApi:SocketNewData("alien",1,calSelfSubInfo,nil,true)
        end
        self.refreshListener=refreshListener
        eventDispatcher:addEventListener("alienShop.refresh",refreshListener)


        local function onPayment(event,data)
            self:curSubTabInfo(selectShop,self.useSubTabNum)
        end
        self.refreshListener2=onPayment
        eventDispatcher:addEventListener("user.pay",onPayment)
    end
end
function allPropDialog:removeListener(selectShop,curSubTab )
    if selectShop == "gems" then
        eventDispatcher:removeEventListener("user.pay",self.refreshListener)
        self.refreshListener = nil
    elseif selectShop == "feat" then
        eventDispatcher:removeEventListener("rpShop.refresh",self.refreshListener)
        self.refreshListener = nil
    elseif selectShop == "alien" then
        eventDispatcher:removeEventListener("alienShop.refresh",self.refreshListener)
        self.refreshListener = nil

        eventDispatcher:removeEventListener("user.pay",self.refreshListener2)
        self.refreshListener2 = nil
    end
end

function allPropDialog:doUserHandler()
    self.maxShowIconNums = 4
    -- print("new allPropDialog self.layerNum====>>>>",self.layerNum)
    -- print("in doUserHandle       curShopType=====>>>",self.curShopType)
    local otherData = nil
    otherData,self.shopNameTb = allShopVoApi:getShopNum()
    self.shopNum = SizeOfTable(self.shopNameTb)
    self.panelLineBg:setVisible(false)
    self.cellLeftSize = CCSizeMake(110,120)
    local function nilFunc()
    end

    self.rShoppingBg = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_rBg.png",CCRect(24,24,2,2),nilFunc)
    self.rShoppingBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - self.cellLeftSize.width - 10,G_VisibleSizeHeight - 110))
    self.rShoppingBg:setPosition(ccp(G_VisibleSizeWidth - 10,20))
    self.rShoppingBg:setAnchorPoint(ccp(1,0))
    self.bgLayer:addChild(self.rShoppingBg)

    self.loadingTipBg =LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_rBg.png",CCRect(24,24,2,2),nilFunc)
    self.loadingTipBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-self.cellLeftSize.width - 10,G_VisibleSizeHeight - 110))
    self.loadingTipBg:setPosition(ccp(G_VisibleSizeWidth - 10,20))
    self.loadingTipBg:setAnchorPoint(ccp(1,0))
    self.bgLayer:addChild(self.loadingTipBg,99)

    local loadingTip = GetTTFLabelWrap(getlocal("loadingDesc"),30,CCSizeMake(self.loadingTipBg:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.loadingTipBg:addChild(loadingTip)
    loadingTip:setColor(G_ColorGray)
    loadingTip:setPosition(ccp(self.loadingTipBg:getContentSize().width*0.5,self.loadingTipBg:getContentSize().height*0.6 + 25))

    self.loadingTipBg:setVisible(false)
    self.loadingTipBg:setPositionX(self.loadingTipBg:getPositionX() + G_VisibleSizeWidth*2)

    if self.curShopType then
        self:addListener(self.curShopType)
        self:refreshShopInfo(self.curShopType)
    end
end

function allPropDialog:initTableView( )
    local function callBack(...)
       return self:eventHandler(...)
    end
    local tvH = G_VisibleSizeHeight - 120
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellLeftSize.width,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local itemH = self.cellLeftSize.height
    -- print("~~~~~~~~~~~~set tv pointY: ", itemH, self.shopNum, tvH)
    if itemH * self.shopNum > tvH then
        local recordY = tvH - itemH * self.shopNum + itemH * (self.curShopNum-1)
        if recordY > 0 then
            recordY = 0
        end
        -- print("~~~~~~~recordY: ", recordY)
        local recordPoint = self.tv:getRecordPoint()
        recordPoint.y = recordY
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function allPropDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.shopNum or 1
    elseif fn=="tableCellSizeForIndex" then
        return  self.cellLeftSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local touchBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
        touchBg:setContentSize(self.cellLeftSize)
        touchBg:setAnchorPoint(ccp(0,0))
        touchBg:setOpacity(0)
        touchBg:setPosition(ccp(0,0))
        cell:addChild(touchBg)

        local cellShopIconName = ""
        local cellShopIconIdx = idx + 1
        for k,v in pairs(self.shopNameTb) do
            if v == cellShopIconIdx then
                cellShopIconName = tostring(k)
                do break end
            end            
        end
        local function shopRefreshCall(object,name,tag)
            -- print("~~~~~~~~~~~~shopRefreshCall: ", tag, self.curShopNum)
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self:removeListener(self.curShopType)
                
                --要在重置self.curShopType 之前清理，否则在self.curShopItem没有重新设置之前会取到错误的值
                if self.rTvCellTb then
                    for k,v in pairs(self.rTvCellTb) do
                        if v then
                            v:stopAllActions()
                        end
                    end
                    self.rTvCellTb = {}
                end
                local selectShop = self.curShopType or ""
                if tag ~= self.curShopNum then
                    self.curShopNum = tag
                    for k,v in pairs(self.shopBtnSpTb) do
                        if k == tag then
                            selectShop = allShopVoApi:getShopTypeByIndex(k)
                            self.useSubTabNum = 1--手动选择某商店时初始打开页签1
                            v:setColor(ccc3(255,255,255))
                            -- self.shopShowNameTb[k]:setColor(G_ColorWhite)
                            if self.chooseLshopBgTb[k] then
                                self.chooseLshopBgTb[k]:setVisible(true)
                            end
                        else
                            v:setColor(G_ColorGray)
                            -- self.shopShowNameTb[k]:setColor(G_ColorYellowPro)
                            if self.chooseLshopBgTb[k] then
                                self.chooseLshopBgTb[k]:setVisible(false)
                            end
                        end
                    end
                end
                
                self.cutOver = true
                self.curShopType = selectShop
                self:addListener(self.curShopType)
                self:refreshShopInfo(selectShop)
            end
        end
        if cellShopIconName ~= "" then
            local shopBtnPic = cellShopIconName.."ShopIcon.png"
            if cellShopIconName == "champion" then
                shopBtnPic = "champ_point.png"
            end
            local shopBtnSp = LuaCCSprite:createWithSpriteFrameName(shopBtnPic,shopRefreshCall)
            shopBtnSp:setAnchorPoint(ccp(0.5,1))
            shopBtnSp:setPosition(touchBg:getContentSize().width/2,touchBg:getContentSize().height-8)
            shopBtnSp:setTouchPriority(-(self.layerNum-1)*20-2)
            shopBtnSp:setIsSallow(false)
            shopBtnSp:setTag(cellShopIconIdx)
            touchBg:addChild(shopBtnSp,2)
            shopBtnSp:setColor(G_ColorGray)
            self.shopBtnSpTb[cellShopIconIdx] = shopBtnSp

            if cellShopIconName=="armorMatrix" then
                shopBtnSp:setScale(0.8)
            end

            local shopName = GetTTFLabelWrap(getlocal(allShopVoApi:getShopShowNameTb()[cellShopIconName]),G_getLS(20,18),CCSizeMake(self.cellLeftSize.width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom,"Helvetica-bold")
            shopName:setAnchorPoint(ccp(0.5,0))
            shopName:setPosition(ccp(touchBg:getContentSize().width/2,touchBg:getContentSize().height - 104))
            shopName:setColor(G_ColorYellowPro)
            touchBg:addChild(shopName,3)
            self.shopShowNameTb[cellShopIconIdx] = shopName

            if self.curShopNum == cellShopIconIdx then
                shopBtnSp:setColor(ccc3(255,255,255))
                -- shopName:setColor(G_ColorWhite)
            end

            local chooseLshopBg = CCSprite:createWithSpriteFrameName("mergedShop_selected.png")
            chooseLshopBg:setAnchorPoint(ccp(0.5,1))
            chooseLshopBg:setPosition(touchBg:getContentSize().width/2,touchBg:getContentSize().height)
            touchBg:addChild(chooseLshopBg,1)
            self.chooseLshopBgTb[cellShopIconIdx] = chooseLshopBg
            if self.curShopNum == cellShopIconIdx then
                chooseLshopBg:setVisible(true)
            else
                chooseLshopBg:setVisible(false)
            end
        end

        
        return cell
    end
end

function allPropDialog:shopCanGoTipInfo(selectShop,otherNeed)
    if self.rShoppingBg then
        self.rShoppingBg:setVisible(false)
    end
    if self.goToTipBg then
        self.goToTipBg:setVisible(true)
    else
        self.goToTipBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ( ) end)
        self.goToTipBg:setContentSize(CCSizeMake(512,G_VisibleSizeHeight - 110))
        self.goToTipBg:setPosition(ccp(G_VisibleSizeWidth - 10,20))
        self.goToTipBg:setAnchorPoint(ccp(1,0))
        -- self.goToTipBg:setOpacity(0)
        self.bgLayer:addChild(self.goToTipBg)
    end

    if self.goToTipDesc == nil then--loadingDesc
        self.goToTipDesc = GetTTFLabelWrap("",33,CCSizeMake(self.goToTipBg:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.goToTipBg:addChild(self.goToTipDesc)
        self.goToTipDesc:setColor(G_ColorGray)
        self.goToTipDesc:setPosition(ccp(self.goToTipBg:getContentSize().width*0.5,self.goToTipBg:getContentSize().height*0.6 + 25))
         if selectShop == "feat" then
            self.goToTipDesc:setFontSize(30)
         end
    else
        if selectShop == "feat" then
            self.goToTipDesc:setFontSize(30)
        else
            self.goToTipDesc:setFontSize(33)
        end
    end

    local function goToCall( )
        local curShopType = self.curShopType or selectShop
        allShopVoApi:removeSelfAllDia()
        G_closeAllCommonDialog()
        if curShopType == "army" then
            if otherNeed and otherNeed == true then
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
                local td=allianceDialog:new(1,3)
                G_AllianceDialogTb[1]=td
                local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
                sceneGame:addChild(dialog,3)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
            end
        elseif curShopType == "champion" and otherNeed == -1 then
            if base.isAllianceSwitch==0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_willOpen"),nil,5)
                do return end
            end
            local buildVo=buildingVoApi:getBuildiingVoByBId(1)
            if buildVo and buildVo.level<5 then --指挥中心5级开放军团
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
                do return end
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
            local td=allianceDialog:new(1,3)
            G_AllianceDialogTb[1]=td
            local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
            sceneGame:addChild(dialog,3)
        else
            G_goToDialog("cn",4)--前往关卡界面
        end
    end
    if self.gotoTipBtn == nil then
        local goToItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",goToCall,nil,"",G_getLS(24,20),11)
        -- goToItem:setScale(0.8)
        goToItem:setAnchorPoint(ccp(0.5,1))
        self.goToItem = goToItem
        self.gotoTipBtn=CCMenu:createWithItem(goToItem);
        self.gotoTipBtn:setTouchPriority(-(self.layerNum-1)*20-2);
        self.gotoTipBtn:setPosition(ccp(self.goToTipBg:getContentSize().width*0.5,self.goToTipBg:getContentSize().height*0.6 - 25))
        self.goToTipBg:addChild(self.gotoTipBtn)
    else
        self.gotoTipBtn:setVisible(true)
    end
    local btnLb = tolua.cast(self.goToItem:getChildByTag(11),"CCLabelTTF")
    if selectShop == "army" then
        self.goToTipDesc:setString(getlocal("joinAllianceCanUse"))
        btnLb:setString(getlocal("alliance_email_title3"))
    elseif selectShop == "feat" then
        self.goToTipDesc:setString(getlocal("rpshop_openTime"))
        self.gotoTipBtn:setVisible(false)
    elseif selectShop == "race" then
        if otherNeed == -1 then-- 数据维护期,不能进入
            -- 状态，数据维护倒计时
            local status,cdTime = killRaceVoApi:getSeasonStatus()
            -- 数据维护期,不能进入
            if status==0 then
                self.goToTipDesc:setString(getlocal("mergeShop_gotoJoinRace"))
                self.gotoTipBtn:setVisible(false)
            elseif status == 3 then
                self.goToTipDesc:setString(getlocal("killRace_match_status_3"))
                self.gotoTipBtn:setVisible(false)
            else--可以展示商店
                self:refreshShopInfo(selectShop)
            end
        else
            self.goToTipDesc:setString(getlocal("joinNeedLv",{otherNeed}))
            btnLb:setString(getlocal("getExperience"))
        end
    elseif selectShop == "bestMixer" then
        if otherNeed==-1 then
            self.goToTipDesc:setString(getlocal("bestMixer_shop_prompt"))
            self.gotoTipBtn:setVisible(false)
        else
            self.goToTipDesc:setString(getlocal("joinNeedLv",{otherNeed}))
            btnLb:setString(getlocal("getExperience"))
        end
    elseif selectShop == "champion" then
        if otherNeed == -1 then
            self.goToTipDesc:setString(getlocal("joinAllianceCanUse"))
            btnLb:setString(getlocal("alliance_email_title3"))
        elseif otherNeed == -2 then
            self.goToTipDesc:setString(getlocal("backstage31001"))
            self.gotoTipBtn:setVisible(false)
        else
            self.goToTipDesc:setString(getlocal("joinNeedLv",{otherNeed}))
            btnLb:setString(getlocal("getExperience"))
        end
    else
        self.goToTipDesc:setString(getlocal("joinNeedLv",{otherNeed}))
        btnLb:setString(getlocal("getExperience"))
    end
end

--切换商店时调用
function allPropDialog:refreshShopInfo(selectShop)
    local isShopOpen,otherNeed = allShopVoApi:isCanGo(selectShop)
    if isShopOpen == false then
        self:shopCanGoTipInfo(selectShop,otherNeed)
        do return end
    elseif self.rShoppingBg then
        if self.goToTipBg then
            self.goToTipBg:setVisible(false)
        end
        self.rShoppingBg:setVisible(true)
    end
    if selectShop ~= "" then
        if self.rightUpBg == nil then
            self.rightUpBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10),function ( ) end)
            self.rightUpBg:setContentSize(CCSizeMake(self.rShoppingBg:getContentSize().width - 8,140))
            self.rightUpBg:setPosition(ccp(self.rShoppingBg:getContentSize().width*0.5,self.rShoppingBg:getContentSize().height - 4 - self.rightUpBg:getContentSize().height*0.5))
            self.rShoppingBg:addChild(self.rightUpBg)
        end

        self:updateLbs(selectShop,self.useSubTabNum)

        --当前商店类页签初始化
        self.curSubTabLbTb = allShopVoApi:getCursubLbStrTb(selectShop)
        self.AllSubTabNums = SizeOfTable(self.curSubTabLbTb)

        
        self:addRefreshBtn()
        
        local function selectSubTabCall(object,name,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.useSubTabNum ~= tag - 100 and self.AllSubTabNums >= tag - 100 then
                --要在重置self.useSubTabNum 之前清理，否则在self.curShopItem没有重新设置之前会取到错误的值
                if self.rTvCellTb then
                    for k,v in pairs(self.rTvCellTb) do
                        if v then
                            v:stopAllActions()
                        end
                    end
                    self.rTvCellTb = {}
                end
                self.useSubTabNum = tag - 100
                self.cutOver = true
                -- print("self.useSubTabNum======>>>>",self.useSubTabNum)
                local function calSelfSubInfo(selectShop,chooseSuTabNum)
                    if self and self.curSubTabInfo then
                        self:curSubTabInfo(selectShop,chooseSuTabNum)
                    end
                end

                --第一次选中某页签时需要加载
                if self.needSocket[self.curShopType] and type(self.needSocket[self.curShopType]) == "table" and self.needSocket[self.curShopType][self.useSubTabNum] == true then
                    self.needSocket[self.curShopType][self.useSubTabNum] = false
                    allShopVoApi:SocketNewData(self.curShopType,self.useSubTabNum,calSelfSubInfo,nil,true)
                else
                    allShopVoApi:SocketNewData(self.curShopType,self.useSubTabNum,calSelfSubInfo)
                end
            end
        end

        local tabScale = 1
        if selectShop == "race" or selectShop == "champion" then
            tabScale = 0.81
        end

        for i=1,self.AllSubTabNums do
            local showStr = self.curSubTabLbTb[i]
            if self.subLbBgTb[i] then
                self.subLbBgTb[i]:setVisible(true)
                self.subLbBgTb[i]:setScale(tabScale)
                self.subLbBgTb[i]:setPosition(ccp(4+self.subLbBgTb[i]:getContentSize().width*0.5 * tabScale+(i -1)*(self.subLbBgTb[i]:getContentSize().width*tabScale+1),self.rightUpBg:getPositionY() - self.rightUpBg:getContentSize().height * 0.5 -  self.subLbBgTb[i]:getContentSize().height*0.5 * tabScale))
                if selectShop == "accessory" then
                    if self.subIconTb[i] then
                        self.subIconTb[i]:setVisible(true)
                    else
                        local subTabIcon = CCSprite:createWithSpriteFrameName(showStr)
                        subTabIcon:setPosition(ccp(self.subLbBgTb[i]:getPositionX(),self.subLbBgTb[i]:getPositionY()-2))
                        subTabIcon:setScale(0.45)
                        self.rShoppingBg:addChild(subTabIcon,3)
                        self.subIconTb[i] = subTabIcon
                    end

                    if self.subLbStrTb[i] then
                        self.subLbStrTb[i]:setVisible(false)
                    end
                else
                    if self.subIconTb[i] then
                        self.subIconTb[i]:setVisible(false)
                    end
                    if self.subLbStrTb[i] then
                        self.subLbStrTb[i]:setString(showStr)
                        self.subLbStrTb[i]:setVisible(true)
                    else
                        local subTabStr = GetTTFLabelWrap(showStr,23,CCSizeMake(self.subLbBgTb[i]:getContentSize().width * tabScale -4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        self.subLbStrTb[i] = subTabStr
                        self.rShoppingBg:addChild(subTabStr,2)
                    end
                    self.subLbStrTb[i]:setPosition(ccp(self.subLbBgTb[i]:getPositionX(),self.subLbBgTb[i]:getPositionY()-2))
                end
            else
                local subTabBg = LuaCCSprite:createWithSpriteFrameName("mergedShop_tabBtn.png",selectSubTabCall)
                subTabBg:setScale(tabScale)
                subTabBg:setPosition(ccp(4+subTabBg:getContentSize().width*0.5*tabScale+(i -1)*(subTabBg:getContentSize().width * tabScale+1),self.rightUpBg:getPositionY() - self.rightUpBg:getContentSize().height * 0.5 -  subTabBg:getContentSize().height*0.5*tabScale))
                subTabBg:setTag(100 + i)
                subTabBg:setTouchPriority(-(self.layerNum-1)*20-3)
                self.subLbBgTb[i] = subTabBg
                self.rShoppingBg:addChild(subTabBg)

                -- local showStr = self.curSubTabLbTb[i]
                if selectShop == "accessory" then
                    local subTabIcon = CCSprite:createWithSpriteFrameName(showStr)
                    subTabIcon:setPosition(ccp(subTabBg:getPositionX(),subTabBg:getPositionY()))
                    subTabIcon:setScale(0.5)
                    self.rShoppingBg:addChild(subTabIcon,3)
                    self.subIconTb[i] = subTabIcon
                else
                    local subTabStr = GetTTFLabelWrap(showStr,20,CCSizeMake(subTabBg:getContentSize().width * tabScale -4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    subTabStr:setPosition(ccp(subTabBg:getPositionX(),subTabBg:getPositionY()-2))
                    self.subLbStrTb[i] = subTabStr
                    self.rShoppingBg:addChild(subTabStr,2)
                end
            end
        end

        local maxTabNums = 0
        if self.subLbBgTb then
            maxTabNums = SizeOfTable(self.subLbBgTb)
        end

        if self.AllSubTabNums < maxTabNums then
            for i=self.AllSubTabNums+1,maxTabNums do
                if self.subLbBgTb[i] then
                    self.subLbBgTb[i]:setVisible(false)
                end
                if self.subIconTb[i] then
                    self.subIconTb[i]:setVisible(false)
                end
                if self.subLbStrTb[i] then
                    self.subLbStrTb[i]:setVisible(false)
                end
            end
        end

        --功能跳转按钮（钻石的物品，异星宝石的宝石分解）
        self:resetGoToBtn()

        -- if selectShop == "feat" then
        --     if self.featBeginTime1 and self.featBeginTime2 then
        --         self.featBeginTime1:setVisible(true)
        --         self.featBeginTime2:setVisible(true)
        --     else
        --         self:addFeatBeginTime()
        --     end
        -- else
        --     if self.featBeginTime1 and self.featBeginTime2 then
        --         self.featBeginTime1:setVisible(false)
        --         self.featBeginTime2:setVisible(false)
        --     end
        -- end
        
        --tip按钮
        local tipBtnX,tipBtnY = self.rightUpBg:getContentSize().width - 20,self.rightUpBg:getContentSize().height*0.7
        if selectShop == "stone" or selectShop == "superequip" then
            tipBtnX = self.rightUpBg:getContentSize().width - 5
            tipBtnY = self.rightUpBg:getContentSize().height * 0.3
        end

        if self.tipBtn == nil then
            local function showTipDiaCall()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                allShopVoApi:showTipDia(self.curShopType or "",self.useSubTabNum or 1,self.layerNum + 1)
            end
            local tipItem=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showTipDiaCall)
            tipItem:setScale(0.8)
            tipItem:setAnchorPoint(ccp(1,0.5))
            self.tipBtn=CCMenu:createWithItem(tipItem);
            self.tipBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            self.tipBtn:setPosition(ccp(tipBtnX,tipBtnY))
            self.rightUpBg:addChild(self.tipBtn)
            if allShopVoApi:tipIsNotShow(selectShop) then
                self.tipBtn:setVisible(false)
            end
        else
            if allShopVoApi:tipIsNotShow(selectShop) then
                self.tipBtn:setVisible(false)
            else
                self.tipBtn:setPosition(ccp(tipBtnX,tipBtnY))
                self.tipBtn:setVisible(true)
            end
        end

    end

    self:useTickDataCall(selectShop)--各商店 在tick里需要的数据初始化
    self.loadingTipBg:setPositionX(self.loadingTipBg:getPositionX() - G_VisibleSizeWidth*2)
    self.loadingTipBg:setVisible(true)

    local function calSelfSubInfo(selectShop)
        if self and self.loadingTipBg then
            self.loadingTipBg:setVisible(false)
            self.loadingTipBg:setPositionX(self.loadingTipBg:getPositionX() + G_VisibleSizeWidth*2)
        end
        if self and self.curSubTabInfo then
            self:curSubTabInfo(selectShop,self.useSubTabNum)
        end
    end

    --无论点击商店哪个页签，第一次打开该商店图标时请求一次数据
    if self.needSocket[self.curShopType] and type(self.needSocket[self.curShopType]) ~= "table" and self.needSocket[self.curShopType] == true then
        self.needSocket[self.curShopType] = false
        allShopVoApi:SocketNewData(self.curShopType,self.useSubTabNum,calSelfSubInfo,nil,true)
    elseif self.needSocket[self.curShopType] and type(self.needSocket[self.curShopType]) == "table" and self.needSocket[self.curShopType][self.useSubTabNum] == true then
        self.needSocket[self.curShopType][self.useSubTabNum] = false
        allShopVoApi:SocketNewData(self.curShopType,self.useSubTabNum,calSelfSubInfo,nil,true)
    else
        allShopVoApi:SocketNewData(self.curShopType,self.useSubTabNum,calSelfSubInfo)
    end
end

--更新用
function allPropDialog:updateLbs(selectShop,chooseSuTabNum)
    local singleW = math.floor((self.rShoppingBg:getContentSize().width - 4)/self.maxShowIconNums)
    local iconStartX = 60
    local showIconY,showIconScale
    local showIconSize
    if selectShop == "gems" then
        showIconScale = 1.2
        showIconY = self.rightUpBg:getContentSize().height*0.5
    else
        if selectShop == "accessory" then
            showIconScale = 0.4
            singleW = 160
        elseif selectShop == "alien" then
            showIconScale = 1
            iconStartX = 60
            singleW = 160
        elseif selectShop == "expe" or selectShop == "feat" then
            showIconScale = 0.4
        elseif selectShop == "superequip" then
            showIconScale = 1
            iconStartX = 45
            showIconSize = 30
        elseif selectShop == "champion" then
            showIconScale = 0.6
            singleW = 200
        else
            showIconScale = 0.6
        end
        showIconY = self.rightUpBg:getContentSize().height*0.7
    end


    if self.rTopIconAndLbTb == nil then
        self.rTopIconAndLbTb = {}
        --目前最多显示4个
        for i=1,self.maxShowIconNums do
            local sIcon = CCSprite:createWithSpriteFrameName("IconGold.png")--小签上面的对应商店图标
            sIcon:setAnchorPoint(ccp(1,0.5))
            self.rightUpBg:addChild(sIcon)
            sIcon:setVisible(false)

            local  rTopDes1 = GetTTFLabel("",G_getLS(22,18),"Helvetica-bold")
            rTopDes1:setAnchorPoint(ccp(0,0.5)) 
            self.rightUpBg:addChild(rTopDes1)
            rTopDes1:setVisible(false)


            local function goToNewDiaCall(tag,object)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                -- print("~~~~~goToNewDiaCall====>>>", self.curShopType, self.useSubTabNum, tag, self.layerNum + 1)
                allShopVoApi:goToNewDia(self.curShopType,self.useSubTabNum or 1,tag,self.layerNum+1)
            end
            local rMenuItem=GetButtonItem("addMoreBtn.png","addMoreBtnDown.png","addMoreBtnDown.png",goToNewDiaCall,i)
            rMenuItem:setScale(0.7)
            local rBtn=CCMenu:createWithItem(rMenuItem)
            rBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            self.rightUpBg:addChild(rBtn)

            table.insert(self.rTopIconAndLbTb, {sIcon,rTopDes1,rBtn})
        end
    end

    local showIcon = allShopVoApi:getCurIconSpName(selectShop)
    local showIconsNum = 0--当前显示的图标数量
    if showIcon then
        local sIcon
        if type(showIcon) == "string" then
            showIconsNum = 1
            sIcon = tolua.cast(self.rTopIconAndLbTb[1][1],"CCSprite")
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(showIcon)
            if frame then
                sIcon:setDisplayFrame(frame)
            end
            sIcon:setVisible(true)
            sIcon:setScale(showIconScale)
            sIcon:setPosition(ccp(iconStartX,showIconY))

        elseif type(showIcon) == "table" then
            showIconsNum = SizeOfTable(showIcon)
            for i=1,showIconsNum do
                sIcon = tolua.cast(self.rTopIconAndLbTb[i][1],"CCSprite")
                local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(showIcon[i])
                if frame then
                    sIcon:setDisplayFrame(frame)
                end
                sIcon:setVisible(true)
                if showIconSize then
                    sIcon:setScale(showIconSize/sIcon:getContentSize().width)
                else
                    sIcon:setScale(showIconScale)
                end
                sIcon:setPosition(ccp(iconStartX+(i-1)*singleW,showIconY)) 
            end
        end
    end
    if showIconsNum < self.maxShowIconNums then
        for i=showIconsNum + 1,self.maxShowIconNums do
            tolua.cast(self.rTopIconAndLbTb[i][1],"CCSprite"):setVisible(false)
        end
    end

    if showIconsNum == 0 then
        iconStartX = 10
    end

    local lb1,lb2,lb3,lb4 = allShopVoApi:getNeedrLb(selectShop,chooseSuTabNum)
    local lbShowNum = 0
    if lb1 then
        local rTopDes1,rBtn
        if type(lb1) == "string" then
            lbShowNum = 1
            rTopDes1 = self.rTopIconAndLbTb[1][2]
            rTopDes1:setString(lb1)
            rTopDes1:setVisible(true)
            rTopDes1:setPosition(ccp(iconStartX,showIconY))

            rBtn = tolua.cast(self.rTopIconAndLbTb[1][3],"CCMenu")
            rBtn:setPosition(iconStartX+rTopDes1:getContentSize().width+25,showIconY)
            if selectShop=="armorMatrix" then
                rBtn:setVisible(false)
            else
                rBtn:setVisible(true)
            end
        elseif type(lb1) == "table" then
            lbShowNum = SizeOfTable(lb1)
            for i=1,lbShowNum do
                rTopDes1 = self.rTopIconAndLbTb[i][2]
                rTopDes1:setString(lb1[i])
                rTopDes1:setVisible(true)
                rTopDes1:setPosition(ccp(iconStartX+(i-1)*singleW,showIconY))
                
                rBtn = tolua.cast(self.rTopIconAndLbTb[i][3],"CCMenu")
                rBtn:setPosition(rTopDes1:getPositionX()+rTopDes1:getContentSize().width+25,showIconY)
                if selectShop == "stone" or selectShop == "superequip" or selectShop=="armorMatrix" then
                    rBtn:setVisible(false)
                else
                    rBtn:setVisible(true)
                end
            end
        end
    end
    if lbShowNum < self.maxShowIconNums then
        for i=lbShowNum + 1,self.maxShowIconNums do
            self.rTopIconAndLbTb[i][2]:setVisible(false)
            local rBtn = tolua.cast(self.rTopIconAndLbTb[i][3],"CCMenu")
            rBtn:setVisible(false)
        end
    end

    if lb2 then
        if self.rTopDes2 then
            self.rTopDes2:removeFromParentAndCleanup(true)
            self.rTopDes2 = nil
        end
        if selectShop == "stone" then
            self.rTopDes2 = GetTTFLabelWrap(lb2,G_getLS(20,18),CCSizeMake(self.rightUpBg:getContentSize().width-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        else
            self.rTopDes2 = GetTTFLabelWrap(lb2,G_getLS(20,18),CCSizeMake(self.rightUpBg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        end
        self.rTopDes2:setAnchorPoint(ccp(0,0.5))
        self.rTopDes2:setColor(G_ColorYellow2)
        self.rightUpBg:addChild(self.rTopDes2)
        self.rTopDes2:setPosition(ccp(10,self.rightUpBg:getContentSize().height*0.3))
    elseif self.rTopDes2 then
        self.rTopDes2:setVisible(false)
    end

    local downBgH = 0
    if lb3 then
        if self.rBottomDes1 then
            self.rBottomDes1:setString(lb3)
            self.rBottomDes1:setVisible(true)
        else
            self.rBottomDes1 = GetTTFLabelWrap(lb3,18,CCSizeMake(self.rShoppingBg:getContentSize().width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
            self.rBottomDes1:setAnchorPoint(ccp(0,0.5))
            self.rShoppingBg:addChild(self.rBottomDes1,2)
        end
        self.rBottomDes1:setPosition(ccp(20,20 + self.rBottomDes1:getContentSize().height/2))
        downBgH = 20 + self.rBottomDes1:getContentSize().height + 20
    elseif self.rBottomDes1 then
        self.rBottomDes1:setVisible(false)
    end


    if lb4 then
        if self.rBottomDes2 then
            self.rBottomDes2:setString(lb4)
            self.rBottomDes2:setVisible(true)
        else
            self.rBottomDes2 = GetTTFLabelWrap(lb4,21,CCSizeMake(self.rShoppingBg:getContentSize().width-150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
            self.rBottomDes2:setAnchorPoint(ccp(0,0.5))
            self.rShoppingBg:addChild(self.rBottomDes2,3)
            self.rBottomDes2:setPosition(ccp(20,20 + self.rBottomDes2:getContentSize().height/2))
        end
        downBgH = 20 + self.rBottomDes2:getContentSize().height

        if lb3 and self.rBottomDes1 then
            self.rBottomDes1:setPosition(ccp(20,downBgH + 10 + self.rBottomDes1:getContentSize().height/2))
            downBgH = downBgH + 10 + self.rBottomDes1:getContentSize().height
        end

        downBgH = downBgH + 20
    elseif self.rBottomDes2 then
        self.rBottomDes2:setVisible(false)
    end

    if downBgH > 0 then
        if self.rightDownBg == nil then
            self.rightDownBg=CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
            self.rightDownBg:setAnchorPoint(ccp(0,0.5))
            self.rShoppingBg:addChild(self.rightDownBg,1)
        else
            self.rightDownBg:setVisible(true)
        end
        self.rightDownBg:setScaleY(downBgH/self.rightDownBg:getContentSize().height)
        self.rightDownBg:setPosition(ccp(6,downBgH/2))
    elseif self.rightDownBg ~= nil then
        self.rightDownBg:setVisible(false)
    end
    return downBgH
end

--切换页签时调用  justReloadRtv
function allPropDialog:curSubTabInfo(selectShop,chooseSuTabNum,justReloadRtv)
    if self==nil or self.bgLayer==nil then
        do return end
    end
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    --刷新显示前清理，避免不必要的渲染
    if self.rTvCellTb then
        for k,v in pairs(self.rTvCellTb) do
            if v then
                v:stopAllActions()
            end
        end
        self.rTvCellTb = {}
    end
    self.rtvRefreshFull = false --右边的tv是否一次性全部刷新显示

    if self.useSubTabNum then
        self:useTickDataCall(selectShop)
    end
    local downBgH = self:updateLbs(selectShop,chooseSuTabNum)

    --tv 的宽高等重置
    local rTvPosX,rTvPosY = 2,downBgH+2
    self.rTvWidth = self.rShoppingBg:getContentSize().width - rTvPosX*2
    self.rTvHeight = self.rightUpBg:getPositionY() - self.rightUpBg:getContentSize().height * 0.5 - 4 - rTvPosY--4是与rightUpBg的间隔

    if selectShop == "army" and chooseSuTabNum == 3 and G_getCurChoseLanguage() == "in" then
        self.cellHeight = 220
    elseif G_isLongLanguage() then
        self.cellHeight=200
    else
        self.cellHeight = 160
    end
    -- tv end
    if self.AllSubTabNums > 0 then
        local tabScale = 1
        if selectShop == "race" or selectShop == "champion" then
            tabScale = 0.81
        end
        if self.subTabBgDown == nil then
            self.subTabBgDown = CCSprite:createWithSpriteFrameName("mergedShop_tabBtnDown.png")
            self.rShoppingBg:addChild(self.subTabBgDown,1)
        else
            self.subTabBgDown:setVisible(true)
        end
        self.subTabBgDown:setScale(tabScale)
        if self.subLbBgTb[chooseSuTabNum] then
            self.subTabBgDown:setPosition(ccp(self.subLbBgTb[chooseSuTabNum]:getPositionX(),self.subLbBgTb[chooseSuTabNum]:getPositionY()))
        else
            self.subTabBgDown:setPosition(ccp(self.subLbBgTb[1]:getPositionX(),self.subLbBgTb[1]:getPositionY()))
        end

        self.rTvHeight = self.rTvHeight - self.subTabBgDown:getContentSize().height*tabScale --60 小签的高度 + 空隙的高度

        if self.tvUpLineSp == nil then
            self.tvUpLineSp = CCSprite:createWithSpriteFrameName("LineCross.png")
            self.tvUpLineSp:setScaleX(self.rTvWidth/self.tvUpLineSp:getContentSize().width)
            self.rShoppingBg:addChild(self.tvUpLineSp)
        else
            self.tvUpLineSp:setVisible(true)
        end
        self.tvUpLineSp:setPosition(ccp(self.rTvWidth*0.5 + rTvPosX,self.rTvHeight + rTvPosY+4))
    else
        if self.subTabBgDown then
            self.subTabBgDown:setVisible(false)
        end
        if self.tvUpLineSp then
            self.tvUpLineSp:setVisible(false)
        end
    end
    self.curShopItem = allShopVoApi:getCurShopItem(selectShop,chooseSuTabNum)

    if self.curShopItem then
        if self.rTv then
            self.rTv:setViewSize(CCSizeMake(self.rTvWidth,self.rTvHeight))
            self.rTv:setPosition(ccp(rTvPosX,rTvPosY))
            if self.cutOver then
                self.cutOver = false
                self.rTv:reloadData()
            elseif (justReloadRtv and justReloadRtv == true) then--专为异元商定的积分明细新增信息时刷新用
                self.rTv:reloadData()
            else
                self.rtvRefreshFull = true
                local recordPoint = self.rTv:getRecordPoint()
                self.rTv:reloadData()
                self.rTv:recoverToRecordPoint(recordPoint)
            end
        else
            local function callBack(...)
               return self:rEventHandler(...)
            end
            local hd= LuaEventHandler:createHandler(callBack)
            self.rTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.rTvWidth,self.rTvHeight),nil)
            self.rTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
            self.rTv:setPosition(ccp(rTvPosX,rTvPosY))
            self.rShoppingBg:addChild(self.rTv)
            self.rTv:setMaxDisToBottomOrTop(120)
        end
    elseif self.curShopItem == nil then
        if self.rTv then
           -- print("error in reload tableView ~~~~~~~~selectShop-----self.useSubTabNum----->>>>",selectShop,self.useSubTabNum)
            self.rTv:removeFromParentAndCleanup(true)----容错机制，未测试
            self.rTv = nil
        end
    end
end

function allPropDialog:rEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.curShopItem then
            if self.curShopType == "alien" then
                return math.ceil(SizeOfTable(self.curShopItem)/2)
            else
                return SizeOfTable(self.curShopItem)
            end
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        if  idx + 1 == 1 and self.curShopType == "diff" and self.useSubTabNum == 2 then
            return  CCSizeMake(self.rTvWidth,self.cellHeight + 40)
        else
            return  CCSizeMake(self.rTvWidth,self.cellHeight)
        end
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local function delayshow()
            if self and cell then
                cell:stopAllActions()

                local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),function ()end)
                cellBg:setContentSize(CCSizeMake(self.rTvWidth-8,self.cellHeight-6))
                cellBg:setOpacity(150)
                cellBg:setPosition(ccp(4,6))
                cellBg:setAnchorPoint(ccp(0,0))
                cell:addChild(cellBg)

                if self.curShopType == "gems" then
                    self:initGemsShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "army" then
                    self:initArmyShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "drill" then
                    self:initDrillShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "expe" then
                    self:initExpeShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "diff" then
                    self:initDiffShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "seiko" then
                    self:initSeikoShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "feat" then
                    self:initFeatShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "race" then
                    self:initRaceShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "alien" then
                    cellBg:setOpacity(0)
                    self:initAlienShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "stone" then
                    self:initStoneShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "accessory" then
                    self:initAccessoryShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "superequip" then
                    self:initSuperEquipShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "tender" then
                    self:initTenderShopInCell(idx + 1,cellBg)
                elseif self.curShopType == "armorMatrix" then
                    self:initArmorMatrixInCell(idx+1,cellBg)
                elseif self.curShopType == "bestMixer" then
                    self:initBestMixerInCell(idx+1,cellBg)
                elseif self.curShopType == "champion" then
                    self:initChampionInCell(idx+1,cellBg)
                end
            end
        end
        if self.rtvRefreshFull == true or idx<=5 then
            delayshow()
        else
            local dly=CCDelayTime:create((idx+1)*0.1)
            local callFunc=CCCallFunc:create(delayshow)
            local seq=CCSequence:createWithTwoActions(dly,callFunc)
            cell:runAction(seq)
            if self.rTvCellTb == nil then
                self.rTvCellTb = {}
            end
            table.insert(self.rTvCellTb,cell)
        end
        return cell
    end
end

------------------------军团锦标赛商店-------------------------
function allPropDialog:initChampionInCell(idx,cellBg)
    local lbNameFontSize = G_getLS(20,18)
    local cellWidth = cellBg:getContentSize().width
    local cellHeight = cellBg:getContentSize().height
    local fontSize = G_getLS(20,18)
    local strPosx = 95

    local shopItem = self.curShopItem[idx]
    local buyData = championshipWarVoApi:getBuyData()
    local warGradeLv = championshipWarVoApi:getGrade()
    local hadNum = 0
    if self.useSubTabNum == 1 then
        buyData = buyData.b1
        hadNum = championshipWarVoApi:getMyPoint()
    else
        hadNum = championshipWarVoApi:getMyCoin()
        if self.useSubTabNum - 1 <= warGradeLv and buyData.b2 then
            buyData = buyData.b2[self.useSubTabNum - 1]
        end
    end
    local id = shopItem.id
    local buyNum = 0 --当前购买次数
    if buyData and type(buyData) == "table" and buyData[id] then
        -- G_dayin(buyData)
        buyNum = buyData[id]
    end
    -- print("~~~~~~~~~buyNum: ", id)
    local limit = shopItem.bn --购买上限
    local reward = shopItem.r
    local cost = shopItem.p --消耗的积分或联赛币
    
    local function showNewPropInfo()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            return true
        end
        return false
    end
    local iconSp, scale = G_getItemIcon(reward, 100, true, self.layerNum, showNewPropInfo)
    iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    iconSp:setAnchorPoint(ccp(0, 0.5))
    iconSp:setPosition(15, cellHeight / 2)
    cellBg:addChild(iconSp)
    local iconWidth = iconSp:getContentSize().width * iconSp:getScaleX()
    local iconHeight = iconSp:getContentSize().height * iconSp:getScaleY()
    
    local numLb = GetTTFLabel("x"..reward.num, fontSize)
    numLb:setAnchorPoint(ccp(1, 0))
    numLb:setPosition(ccp(iconSp:getContentSize().width - 5, 5))
    numLb:setScale(1 / scale)
    iconSp:addChild(numLb, 3)
    
    local numBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function ()end)
    numBg:setAnchorPoint(ccp(1, 0))
    numBg:setContentSize(CCSizeMake(numLb:getContentSize().width * numLb:getScale() + 5, numLb:getContentSize().height * numLb:getScale() - 3))
    numBg:setPosition(ccp(iconSp:getContentSize().width - 5, 5))
    numBg:setOpacity(150)
    iconSp:addChild(numBg, 2)
    
    local nameLb = GetTTFLabel(reward.name, lbNameFontSize,true)
    if nameLb:getContentSize().width > cellWidth - 280 then
        nameLb = GetTTFLabelWrap(reward.name, lbNameFontSize, CCSizeMake(cellWidth - 280, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
    end
    nameLb:setAnchorPoint(ccp(0, 0.5))
    nameLb:setPosition(15 + iconWidth + 10, cellHeight - nameLb:getContentSize().height / 2 - 20)
    nameLb:setColor(G_ColorYellowPro)
    cellBg:addChild(nameLb)
    
    if limit > 0 then
        local limitLb = GetTTFLabel("("..buyNum.."/"..limit..")", lbNameFontSize)
        limitLb:setAnchorPoint(ccp(0, 0.5))
        limitLb:setPosition(nameLb:getPositionX() + nameLb:getContentSize().width, nameLb:getPositionY())
        cellBg:addChild(limitLb)
    end
    
    local descLb = GetTTFLabelWrap(getlocal(reward.desc), lbNameFontSize, CCSizeMake(cellWidth - 260, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(15 + iconWidth + 10, (nameLb:getPositionY() - nameLb:getContentSize().height / 2) * 0.5)
    cellBg:addChild(descLb)
    
    local function buyHandler()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3ExchangeSDialog"
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if championshipWarVoApi:isRestBattle(true) == true then
                do return end
            end
            local buyType,costName
            local grade
            if self.useSubTabNum == 1 then
                buyType = 1
                costName = getlocal("serverwar_point")
            else
                buyType = 2
                costName = getlocal("championshipWar_coin_name")
                grade=self.useSubTabNum - 1
            end

            -- local function realBuy()
            --     local function buyCallBack()
            --         G_showRewardTip({reward}, true)
            --         G_addPlayerAward(reward.type, reward.key, reward.id, reward.num, nil, true)
            --         self:refreshShopInfo(self.curShopType,self.useSubTabNum)
            --     end
            --     championshipWarVoApi:championshipWarShopBuyNew(buyType, id, grade, buyCallBack)
            -- end
            -- local key = "champion_buy"
            -- local function secondTipFunc(flag)
            --     local sValue = base.serverTime .. "_" .. flag
            --     G_changePopFlag(key, sValue)
            -- end
            -- if G_isPopBoard(key) then
            --     G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), getlocal("ladder_shopBuy", {cost..costName, reward.name}), true, realBuy, secondTipFunc)
            -- else
            --     realBuy()
            -- end
            local costImg
            if self.useSubTabNum == 1 then
                costImg = "champ_point.png"
            else
                costImg = "champ_coin.png"
            end

            local function callback(num)
                local function buyCallBack()
                    local Rreward = G_clone(reward)
                    Rreward.num = Rreward.num*num
                    G_showRewardTip({Rreward}, true)
                    G_addPlayerAward(Rreward.type, Rreward.key, Rreward.id, Rreward.num, nil, true)
                    self:refreshShopInfo(self.curShopType,self.useSubTabNum)
                end
                championshipWarVoApi:championshipWarShopBuyNew(buyType, id, grade, num, buyCallBack)
            end
            local maxNum = math.min(math.floor(hadNum/cost),limit-buyNum)
            local sd=acRcxl3ExchangeSDialog:new()
            sd:init(self.layerNum+1,shopItem.nfr,{costImg},{cost},{callback=callback,maxNum=maxNum,coinPic=true,btnLable="code_gift"})
        end
    end
    local priority = -(self.layerNum - 1) * 20 - 2
    local buyItem = G_createBotton(cellBg, ccp(cellWidth - 70, cellHeight / 2 - 20), {getlocal("code_gift")}, "BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png", buyHandler, 0.7, priority)
    
    if (hadNum < cost) or (limit > 0 and buyNum >= limit) then
        buyItem:setEnabled(false)
    end
    local costImg
    if self.useSubTabNum == 1 then
        costImg = "champ_point.png"
    else
        costImg = "champ_coin.png"
    end
    local costSp = CCSprite:createWithSpriteFrameName(costImg)
    costSp:setAnchorPoint(ccp(0, 0.5))
    local scale = 32 / costSp:getContentSize().width
    costSp:setScale(scale)
    cellBg:addChild(costSp)
    local costLb = GetTTFLabel(cost, lbNameFontSize)
    costLb:setAnchorPoint(ccp(0, 0.5))
    if hadNum < cost then
        costLb:setColor(G_ColorRed)
    end
    cellBg:addChild(costLb)
    local costWidth = costSp:getContentSize().width * scale + costLb:getContentSize().width + 5
    costSp:setPosition(cellWidth - 70 - costWidth / 2, cellHeight / 2 + 25)
    costLb:setPosition(costSp:getPositionX() + costSp:getContentSize().width * scale + 5, costSp:getPositionY())

    if self.useSubTabNum > 1 and self.useSubTabNum - 1 > warGradeLv then
        buyItem:setEnabled(false)
        local function tmpFunc()
      
        end
        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
        maskSp:setOpacity(255)
        maskSp:setContentSize(cellBg:getContentSize())
        maskSp:setPosition(getCenterPoint(cellBg))
        cellBg:addChild(maskSp)

        local maskLb = GetTTFLabelWrap(getlocal("mergeShop_champion_unlockTip", {self.useSubTabNum - 1}), G_t12, CCSizeMake(maskSp:getContentSize().width-20, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        maskLb:setAnchorPoint(ccp(0.5, 0.5))
        maskLb:setPosition(ccp(maskSp:getContentSize().width / 2, maskSp:getContentSize().height / 2))
        maskSp:addChild(maskLb)
    end
end

--超级装备兑换商店
function allPropDialog:initSuperEquipShopInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local fontSize = 20
    local strPosx = 95
    local item=self.curShopItem[idx]
    local rewardTb=FormatItem(item.reward)
    if(rewardTb and rewardTb[1])then
        local reward=rewardTb[1]
        local buyNum = superEquipVoApi:getShopItemBuyNum(item.key)--购买次数
        local limitNum,costType = superEquipVoApi:getShopItemLimit(item.key)--购买数量上限
        local cost,gemCost = superEquipVoApi:getShopItemPrice(item.key,buyNum)
        if cost then
            cost = FormatItem(cost)
            cost = cost[1]
            if cost.type == "u" and cost.key == "r4" then
                cost.pic = "resource_r4.png"
            elseif cost.type == "p" then
                if cost.key == "p4001" then
                    cost.pic = "superEquip_element1.png"--"superEquip_element1_1.png"
                elseif cost.key == "p4002" then
                    cost.pic = "superEquip_element2.png"--"superEquip_element2_1.png"
                end
            end
        end
        
        local function checkIfShowInfo()
            if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                return true
            end
            return false
        end

        local icon=G_getItemIcon(reward,80,true,self.layerNum,checkIfShowInfo)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(10,cellHeight*0.5)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBg:addChild(icon)

        local nameLb=GetTTFLabelWrap(reward.name,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
        nameLb:setPosition(strPosx,cellHeight-30)
        nameLb:setAnchorPoint(ccp(0,1))
        cellBg:addChild(nameLb)
        if(reward.num>1)then
            local numLb=GetTTFLabel("x"..FormatNumber(reward.num),fontSize)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(icon:getPositionX()+73,icon:getPositionY()-37))
            numLb:setColor(ccc3(205,253,255))
            cellBg:addChild(numLb)
        end
        
        local currentNum = limitNum - buyNum
        if currentNum < 0 then
            currentNum = 0
        end
        local buyNumLb
        if costType == 0 then
            buyNumLb = GetTTFLabel(getlocal("arena_numLeft",{currentNum}),lbNameFontSize)
        elseif costType == 1 then
            buyNumLb=GetTTFLabel(getlocal("equip_explore_num",{currentNum}),lbNameFontSize)
        elseif costType == 2 then
            buyNumLb=GetTTFLabel(getlocal("equip_explore_num_week",{currentNum}),lbNameFontSize)
        end
        if currentNum == 0 then
          buyNumLb:setColor(G_ColorRed)
        end
        buyNumLb:setAnchorPoint(ccp(0,0))
        buyNumLb:setPosition(ccp(strPosx,40))
        cellBg:addChild(buyNumLb)

        -- local descMaxH = buyNumLb:getPositionY() - buyNumLb:getContentSize().height
        -- local descLb=GetTTFLabelWrap(getlocal(reward.desc),20,CCSizeMake(self.rTvWidth-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        -- descLb:setAnchorPoint(ccp(0,1))
        -- descLb:setPosition(strPosx,cellHeight/2)
        -- descLb:setColor(G_subTitleColor)
        -- cellBg:addChild(descLb)


        -- if descLb:getContentSize().height > descMaxH then
        --     nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
        --     descLb:setPosition(strPosx,descMaxH * 0.5+10)
        --     descLb:setFontSize(18)
        -- end

        local priceIcon,iconScale=G_getItemIcon(cost, 35, true, self.layerNum)
        -- priceIcon:setScale(35/priceIcon:getContentSize().width)
        cellBg:addChild(priceIcon)
        local priceLb=GetTTFLabel(FormatNumber(cost.num),fontSize)
        local hadNum
        if cost.type == "u" and cost.key == "r4" then
            hadNum = playerVoApi:getR4()
        else
            hadNum=bagVoApi:getItemNumId(cost.id)
        end
        if(hadNum<cost.num)then
            priceLb:setColor(G_ColorRed)
        end
        priceLb:setAnchorPoint(ccp(0,0.5))
        cellBg:addChild(priceLb)
        
        local function onClickBuy(tag,object)
            if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self:buyItemForSuperEquip(tag)
            end
        end
        local buyItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",onClickBuy,idx,getlocal("code_gift"),self.exchangeBtnLbSize)
        buyItem:setScale(self.exchangeBtnScale)
        local buyBtn=CCMenu:createWithItem(buyItem)
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        buyBtn:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
        cellBg:addChild(buyBtn)

        priceIcon:setPosition(ccp(buyBtn:getPositionX() -25,cellHeight*0.6));
        priceLb:setPosition(ccp(buyBtn:getPositionX() -5,cellHeight*0.6))

        if(gemCost and gemCost>0)then
            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            cellBg:addChild(gemIcon)
            local gemLb=GetTTFLabel(gemCost,fontSize)
            if(playerVoApi:getGems()<gemCost)then
                gemLb:setColor(G_ColorRed)
            end
            gemLb:setAnchorPoint(ccp(0,0.5))
            
            gemIcon:setPosition(priceIcon:getPositionX(),cellHeight*0.5)
            gemLb:setPosition(priceLb:getPositionX(),cellHeight*0.5)

            priceIcon:setPositionY(cellHeight*0.8)
            priceLb:setPositionY(cellHeight*0.8)

            cellBg:addChild(gemLb) 
        end 
    end     
end

--配件兑换商店
function allPropDialog:initAccessoryShopInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local fontSize = 20
    local strPosx = 95
    local item=self.curShopItem[idx]
    local rewardTb=FormatItem(item.reward)
    if(rewardTb and rewardTb[1])then
        local reward=rewardTb[1]
        local icon=G_getItemIcon(reward,80)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(10,cellHeight*0.5)
        cellBg:addChild(icon)

        local nameLb=GetTTFLabelWrap(reward.name,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
        nameLb:setPosition(strPosx,cellHeight-30)
        nameLb:setAnchorPoint(ccp(0,1))
        cellBg:addChild(nameLb)
        if(reward.num>1)then
            local numLb=GetTTFLabel("x"..FormatNumber(reward.num),fontSize)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(icon:getPositionX()+73,icon:getPositionY()-37))
            numLb:setColor(ccc3(205,253,255))
            cellBg:addChild(numLb)
        end

        local descMaxH = nameLb:getPositionY() - nameLb:getContentSize().height
        local descLb=GetTTFLabelWrap(getlocal(reward.desc),20,CCSizeMake(self.rTvWidth-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(strPosx,descMaxH*0.5)
        descLb:setColor(G_subTitleColor)
        cellBg:addChild(descLb)


        if descLb:getContentSize().height > descMaxH then
            nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
            descLb:setPosition(strPosx,descMaxH * 0.5+10)
            descLb:setFontSize(18)
        end
    end
    local iconName
    local price
    local costProp
    for k,v in pairs(item.price) do
        if(k=="p8")then
            iconName="accessoryP8_1.png"
        elseif(k=="p9")then
            iconName="accessoryP9_1.png"
        else
            iconName="accessoryP10_1.png"
        end
        costProp=k
        price=v
    end
    local priceIcon=CCSprite:createWithSpriteFrameName(iconName)
    priceIcon:setScale(40/priceIcon:getContentSize().width)
    cellBg:addChild(priceIcon)
    local priceLb=GetTTFLabel(FormatNumber(price),fontSize)
    local selfProp=accessoryVoApi:getShopPropNum()
    if(selfProp[costProp]<price)then
        priceLb:setColor(G_ColorRed)
    end
    priceLb:setAnchorPoint(ccp(0,0.5))
    cellBg:addChild(priceLb)
    
    local function onClickBuy(tag,object)
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            self:buyItemForAccessory(tag)
        end
    end
    local buyItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",onClickBuy,idx,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize)
    buyItem:setScale(self.exchangeBtnScale)
    local buyBtn=CCMenu:createWithItem(buyItem)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    buyBtn:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(buyBtn)

    priceIcon:setPosition(ccp(buyBtn:getPositionX() -20,cellHeight*0.6));
    priceLb:setPosition(ccp(buyBtn:getPositionX() -5,cellHeight*0.6))

    if(item.gems>0)then
        local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
        cellBg:addChild(gemIcon)
        local gemLb=GetTTFLabel(item.gems,fontSize)
        if(playerVoApi:getGems()<item.gems)then
            gemLb:setColor(G_ColorRed)
        end
        gemLb:setAnchorPoint(ccp(0,0.5))
        
        gemIcon:setPosition(priceIcon:getPosition())
        gemLb:setPosition(priceLb:getPosition())

        priceIcon:setPositionY(priceIcon:getPositionY() + 30)
        priceLb:setPositionY(priceLb:getPositionY() + 30)

        cellBg:addChild(gemLb) 
    end    
end
------------------------代币商店（极品融合器）---------------------
function allPropDialog:initBestMixerInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local shelfId = "i"..idx
    local shelfData = self.curShopItem[shelfId]
    if shelfData == nil then
        do return end
    end

    local propData = shelfData.get
    local propData1 = FormatItem(propData)
    propData = propData1[1]
    -- 货品icon
    local propIcon=propData.pic
    -- 货品名称
    local namestr=propData.name
    -- 货品数量
    local propNum=propData.num

    local propSp=G_getItemIcon(propData,80)
    local iconScale = 80/propSp:getContentSize().width
    propSp:setScale(iconScale)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp)

    -- 名称
    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setAnchorPoint(ccp(0,0.5))
    lbName:setPosition(strPosx,cellHeight-30)
    cellBg:addChild(lbName)

    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local descLb = GetTTFLabelWrap(getlocal(propData.desc),20,CCSizeMake(self.rTvWidth - 230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(strPosx,descMaxH*0.5)
    cellBg:addChild(descLb,2)
    descLb:setColor(G_subTitleColor)

    if descLb:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(18)
    end

    -- 兑换方法
    local function exchange()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local lvLimit = bestMixerVoApi:getAchieveLimit(shelfData.type)
            if achievementVoApi:getAchievementLv()<lvLimit then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_put_prompt_1",{lvLimit}),28)
                do return end
            end
            if(bestMixerVoApi:getMyMixCoin()<shelfData.coinCost)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("bestMixer_shop_buy_prompt"),28)
                do return end
            end
            local leftNum = shelfData.limit-bestMixerVoApi:getShopBuyNum(shelfId)
            if leftNum<=0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                do return end
            end
            local function sureToBuyHandler(buyNum)
                local function okHandler()
                    local function buyCallback()
                        local reward = G_clone(propData1)
                        for k,v in pairs(reward) do
                            v.num = buyNum
                            reward[k].num = buyNum
                            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                        end
                        G_showRewardTip(reward)
                        self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                    end
                    bestMixerVoApi:requestShopBuy(buyCallback,shelfId,buyNum,shelfData.coinCost*buyNum)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("bestMixer_shop_buy_prompt1",{shelfData.coinCost*buyNum}),nil,self.layerNum+1)
            end
            -- 可以批量购买
            if shelfData.bulkbuy==1 then
                local costTb = {}
                costTb["bestMixer_mixCoin"]=shelfData.coinCost
                smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,propData,costTb,sureToBuyHandler,leftNum,nil,getlocal("buy"))
            else
                sureToBuyHandler(1)
            end
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,nil,self.exchangeBtnLbSize)
    local btnScale = self.exchangeBtnScale
    exchangeItem:setScale(btnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,cellHeight/3))
    cellBg:addChild(exchangeBtn)

    local priceIcon=CCSprite:createWithSpriteFrameName("bestMixerShopIcon.png")
    priceIcon:setScale((45/priceIcon:getContentSize().width)/btnScale)
    exchangeItem:addChild(priceIcon)
    local priceLb=GetTTFLabel(FormatNumber(shelfData.coinCost),20)
    if(bestMixerVoApi:getMyMixCoin()<shelfData.coinCost)then
        priceLb:setColor(G_ColorRed)
    end
    priceLb:setAnchorPoint(ccp(0,0.5))
    exchangeItem:addChild(priceLb)
    priceIcon:setPosition(exchangeItem:getContentSize().width/2-30,exchangeItem:getContentSize().height/2)
    priceLb:setPosition(exchangeItem:getContentSize().width/2-8,priceIcon:getPositionY())
    priceLb:setScale(1/btnScale)

    local leftNum = shelfData.limit-bestMixerVoApi:getShopBuyNum(shelfId)
    if shelfData.limit<=0 then
        leftNum = getlocal("infinity")
    end
    local leftNumLb = GetTTFLabelWrap(getlocal("killRace_shop_buy_permit",{leftNum}),lbNameFontSize,CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    leftNumLb:setAnchorPoint(ccp(0.5,1))
    leftNumLb:setPosition(propSp:getPositionX()+40,cellHeight/2-40-5)
    cellBg:addChild(leftNumLb)
    if type(leftNum)=="number" and leftNum<=0 then
        leftNumLb:setColor(G_ColorRedFlower)
    end

    local lvLimit = bestMixerVoApi:getAchieveLimit(shelfData.type)
    local lvLimitLb = GetTTFLabelWrap(getlocal("achievement_level",{lvLimit}),lbNameFontSize,CCSizeMake(125,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lvLimitLb:setAnchorPoint(ccp(0.5,0.5))
    lvLimitLb:setPosition(exchangeBtn:getPositionX(),cellHeight*2/3+10)
    cellBg:addChild(lvLimitLb)
    if achievementVoApi:getAchievementLv()<lvLimit then
        lvLimitLb:setColor(G_ColorRedFlower)
    end
end
------------------------海兵方阵商店---------------------
function allPropDialog:initArmorMatrixInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local shelfId = idx
    local shelfData = self.curShopItem[shelfId]
    if shelfData == nil then
        do return end
    end

    local propData = shelfData.get
    local propData1 = FormatItem(propData)
    propData = propData1[1]
    -- 货品icon
    local propIcon=propData.pic
    -- 货品名称
    local namestr=propData.name
    -- 货品数量
    local propNum=propData.num

    local propSp=G_getItemIcon(propData,80)
    local iconScale = 80/propSp:getContentSize().width
    propSp:setScale(iconScale)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp)

    -- 名称
    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth - 200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setAnchorPoint(ccp(0,0.5))
    lbName:setPosition(strPosx,cellHeight-30)
    cellBg:addChild(lbName)

    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local descLb = GetTTFLabelWrap(propData.desc,20,CCSizeMake(self.rTvWidth - 200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(strPosx,descMaxH*0.5)
    cellBg:addChild(descLb,2)
    descLb:setColor(G_subTitleColor)

    if descLb:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(18)
    end

    -- 兑换方法
    local function exchange()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if armorMatrixVoApi:getBuyCdTime()<0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9056"),28)
                do return end
            end
            local function selectCallBack(costItems)
                local function buyCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        local rewardTb = G_clone(propData1)
                        if sData.data.armor then
                            if sData.data.armor.info then
                                armorMatrixVoApi:updateInfo(sData.data.armor.info)
                            end
                            if sData.data.armor.shopAt then
                                armorMatrixVoApi:setShopBuyTime(sData.data.armor.shopAt)
                            end
                            if sData.data.armor.reward then
                                local award = FormatItem(sData.data.armor.reward)
                                for k,v in pairs(award) do
                                    G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                                    table.insert(rewardTb,v)
                                end
                            end
                        end
                        if rewardTb then
                            G_showRewardTip(rewardTb)
                        end
                        playerVoApi:setGems(playerVoApi:getGems()-shelfData.costGem)
                    end
                end
                socketHelper:armorMatrixShopBuy(buyCallBack,idx,shelfData.costGem,costItems)
            end
            local bagList = armorMatrixVoApi:getBagList(true,shelfData.cost)
            local costArmorCfg = armorMatrixVoApi:getCfgByMid(shelfData.cost)
            local getArmorCfg = armorMatrixVoApi:getCfgByMid(propData.key)
            local descStr = getlocal("armorMatrix_select_desc",{shelfData.costNum,getlocal("armorMatrix_color_"..costArmorCfg.quality),getlocal(costArmorCfg.name),propNum,getlocal("armorMatrix_color_"..getArmorCfg.quality),namestr})
            armorMatrixVoApi:showSelectSmallDialog(self.layerNum+1,selectCallBack,self,bagList,shelfData,descStr)
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,getlocal("code_gift"),self.exchangeBtnLbSize)
    exchangeItem:setScale(self.exchangeBtnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,cellHeight/2))
    cellBg:addChild(exchangeBtn)

end
------------------------超时空补给舰商店---------------------
function allPropDialog:initTenderShopInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local shelfId = "i"..idx
    local shelfData = self.curShopItem[shelfId]
    if shelfData == nil then
        do return end
    end

    local propData = shelfData.get
    local propData1 = FormatItem(propData)
    propData = propData1[1]
    -- 货品icon
    local propIcon=propData.pic
    -- 货品名称
    local namestr=propData.name
    -- 货品数量
    local propNum=propData.num


    local propSp=G_getItemIcon(propData,80)
    local iconScale = 80/propSp:getContentSize().width
    propSp:setScale(iconScale)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp)

    -- 名称
    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setAnchorPoint(ccp(0,0.5))
    lbName:setPosition(strPosx,cellHeight-30)
    cellBg:addChild(lbName)

    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local descLb = GetTTFLabelWrap(getlocal(propData.desc),20,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(strPosx,descMaxH*0.5)
    cellBg:addChild(descLb,2)
    descLb:setColor(G_subTitleColor)

    if descLb:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(18)
    end
    
    -- 数量
    local pointLb=GetTTFLabel("x"..propNum,lbNameFontSize)
    pointLb:setAnchorPoint(ccp(1,0))
    pointLb:setPosition(ccp(propSp:getContentSize().width-5,5))
    pointLb:setScale(1/iconScale)
    propSp:addChild(pointLb)

    local leftNum = shelfData.limit-tenderVoApi:getShopItemBuyTimes(shelfId)
    if shelfData.limit<=0 then
        leftNum = getlocal("infinity")
    end
    -- 价格
    local moneyNum = shelfData.expCost
    -- 已有货币
    local hasCoinNum = tenderVoApi:getExp()
    -- 兑换方法
    local function exchange()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if type(leftNum)=="number" then
                if leftNum<=0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                    do return end
                end
            end
            -- 货币不足
            if hasCoinNum<moneyNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_shop_exp_not_enough"),28)
                do return end
            end
            local maxBuyNum = 99
            if type(leftNum) == "number" then
                maxBuyNum = math.min(maxBuyNum,leftNum)
            end
            local function sureToBuy(buyNum)
                local totalCost = moneyNum * buyNum
                -- 货币不足
                if hasCoinNum<totalCost then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tender_shop_exp_not_enough"),28)
                    do return end
                end

                local function buyCallBack()
                    -- 添加道具
                    for k,v in pairs(propData1) do
                        v.num = v.num * buyNum
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                    end
                    G_showRewardTip(propData1)
                    self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                end
                tenderVoApi:requestShopBuy(buyCallBack,shelfId,buyNum)
            end

            local costTb = {}
            costTb["tender_exp"]=moneyNum
            smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,propData,costTb,sureToBuy,maxBuyNum,nil,getlocal("code_gift"))
            
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange)
    exchangeItem:setScale(self.exchangeBtnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(exchangeBtn)

    local priceSp = CCSprite:createWithSpriteFrameName("tender_exp_icon.png")
    priceSp:setAnchorPoint(ccp(1,0.5))
    priceSp:setPosition(exchangeItem:getContentSize().width/2-5,exchangeItem:getContentSize().height/2)
    priceSp:setScale(50/priceSp:getContentSize().height)
    exchangeItem:addChild(priceSp)

    local priceLb = GetTTFLabel(FormatNumber(moneyNum),G_t5)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(exchangeItem:getContentSize().width/2,exchangeItem:getContentSize().height/2)
    exchangeItem:addChild(priceLb)
    if hasCoinNum<moneyNum then
        priceLb:setColor(G_ColorRedFlower)
    end

    local leftNumLb = GetTTFLabelWrap(getlocal("aw_stone_shop_left",{leftNum}),lbNameFontSize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    leftNumLb:setAnchorPoint(ccp(0.5,0.5))
    leftNumLb:setPosition(exchangeBtn:getPositionX(),cellHeight*0.65)
    cellBg:addChild(leftNumLb)
    if type(leftNum)=="number" and leftNum<=0 then
        leftNumLb:setColor(G_ColorRedFlower)
    end
end
------------------------异星宝石商店---------------------
function allPropDialog:initStoneShopInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local shelfId = "i"..idx
    local shelfData = self.curShopItem[shelfId]
    if shelfData == nil then
        do return end
    end

    local propData = shelfData.reward
    propData = FormatItem(propData)
    propData = propData[1]
    -- 货品icon
    local propIcon=propData.pic
    -- 货品名称
    local namestr=propData.name
    -- 货品数量
    local propNum=propData.num


    local propSp=G_getItemIcon(propData,80)
    local iconScale = 80/propSp:getContentSize().width
    propSp:setScale(iconScale)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp)

    -- 名称
    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setAnchorPoint(ccp(0,0.5))
    lbName:setPosition(strPosx,cellHeight-30)
    cellBg:addChild(lbName)

    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local descLb = GetTTFLabelWrap(getlocal(propData.desc),20,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(strPosx,descMaxH*0.5)
    cellBg:addChild(descLb,2)
    descLb:setColor(G_subTitleColor)

    if descLb:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(18)
    end
    
    -- 数量
    local pointLb=GetTTFLabel("x"..propNum,lbNameFontSize)
    pointLb:setAnchorPoint(ccp(1,0))
    pointLb:setPosition(ccp(propSp:getContentSize().width-5,5))
    pointLb:setScale(1/iconScale)
    propSp:addChild(pointLb)

    local leftNum = shelfData.limit-alienWeaponStoneVoApi:getShopItemBuyId(shelfId)
    if shelfData.limit<=0 then
        leftNum = getlocal("infinity")
    end
    -- 价格
    local moneyNum = alienWeaponStoneVoApi:getShopItemPrice(shelfId)
    moneyNum=alienWeaponStoneVoApi:getBuff35Value(shelfId, moneyNum)
    -- 已有货币
    local hasCoinNum = alienWeaponStoneVoApi:getHasCoinNum(shelfData.costType)
    -- 兑换方法
    local function exchange()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if type(leftNum)=="number" then
                if leftNum<=0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
                    do return end
                end
            end
            -- 货币不足
            if hasCoinNum<moneyNum then
                if shelfData.costType==3 then
                    local function sureCallBack( ... )
                        allShopVoApi:removeSelfAllDia()
                    end
                    GemsNotEnoughDialog(nil,nil,moneyNum-hasCoinNum,self.layerNum+1,moneyNum,sureCallBack)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_prop",{getlocal("aw_stone_prop_name_"..shelfData.costType)}),28)
                end
                do return end
            end
            local maxBuyNum = 99
            if type(leftNum)=="number" then
                maxBuyNum = math.min(leftNum, maxBuyNum)
            end
            local function sureToBuy( buyNum )
                local totalCost = alienWeaponStoneVoApi:getShopItemTotalCost(shelfId,buyNum)
                totalCost=alienWeaponStoneVoApi:getBuff35Value(shelfId, totalCost)
                -- 货币不足
                if hasCoinNum<totalCost then
                    if shelfData.costType==3 then
                        local function sureCallBack( ... )
                        allShopVoApi:removeSelfAllDia()
                    end
                        GemsNotEnoughDialog(nil,nil,totalCost-hasCoinNum,self.layerNum+1,totalCost,sureCallBack)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_prop",{getlocal("aw_stone_prop_name_"..shelfData.costType)}),28)
                    end
                    do return end
                end
                local function buyCallBack(rewardData)
                    alienWeaponStoneVoApi:addShopItem(shelfId,buyNum)
                    -- 扣掉花费钻石
                    if shelfData.costType==3 then
                        playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                    end
                    if rewardData then
                        local reward = FormatItem(rewardData)
                        -- 处理获得的道具
                        if reward then
                            -- 添加道具
                            for k,v in pairs(reward) do
                                G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num))
                            end
                            -- 显示获得动画
                            G_showRewardTip(reward)
                        end
                    end
                    self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                end
                alienWeaponStoneVoApi:requestShopBuy(buyCallBack,shelfId,buyNum,shelfData.costType,totalCost)
            end

            local costTb = {}
            if shelfData.costType==3 then
                costTb["gem"]="alienStone_"..shelfId
            else
                costTb["alienStone_"..shelfData.costType]="alienStone_"..shelfId
            end 

            smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,propData,costTb,sureToBuy,maxBuyNum,nil,getlocal("code_gift"))
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange)
    exchangeItem:setScale(self.exchangeBtnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(exchangeBtn)

    local picName = "alien_stone_prop_"..shelfData.costType..".png"
    if shelfData.costType==3 then
        picName = "IconGold.png"
    end
    local priceSp = CCSprite:createWithSpriteFrameName(picName)
    priceSp:setAnchorPoint(ccp(1,0.5))
    priceSp:setPosition(exchangeItem:getContentSize().width/2-5,exchangeItem:getContentSize().height/2)
    priceSp:setScale(45/priceSp:getContentSize().height)
    exchangeItem:addChild(priceSp)

    local priceLb = GetTTFLabel(FormatNumber(moneyNum),G_t5)
    priceLb:setAnchorPoint(ccp(0,0.5))
    priceLb:setPosition(exchangeItem:getContentSize().width/2,exchangeItem:getContentSize().height/2)
    exchangeItem:addChild(priceLb)
    if hasCoinNum<moneyNum then
        priceLb:setColor(G_ColorRedFlower)
    end

    local leftNumLb = GetTTFLabelWrap(getlocal("aw_stone_shop_left",{leftNum}),lbNameFontSize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    leftNumLb:setAnchorPoint(ccp(0.5,0.5))
    leftNumLb:setPosition(exchangeBtn:getPositionX(),cellHeight*0.65)
    cellBg:addChild(leftNumLb)
    if type(leftNum)=="number" and leftNum<=0 then
        leftNumLb:setColor(G_ColorRedFlower)
    end
end
------------------------异星商店------------------------
function allPropDialog:initAlienShopInCell(idx,cellBg)
    local lbNameFontSize,nameSubPosY,desSize2,iconShowSize = 20,30,20,80
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local maxIndex = idx*2
    for index=maxIndex-1,maxIndex do
        local shelfData = self.curShopItem[index]

        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1),cellClick)
        backSprie:setContentSize(CCSizeMake((self.rTvWidth - 10)/2,cellHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        if index%2==0 then
            backSprie:setAnchorPoint(ccp(1,0))
            backSprie:setPosition(ccp(self.rTvWidth-7,0))
        else
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(0,0))
        end
        cellBg:addChild(backSprie,1)

        -- 货品icon
        local propIcon=shelfData.pic
        -- 货品名称
        local namestr=shelfData.name
        -- 货品数量*倍率
        local numStr=shelfData.num*shelfData.rate
        -- 货品的key去掉首字母
        local priceTypeId = RemoveFirstChar(shelfData.priceType)
        local iconbg = shelfData.iconbg
        local propSpbg=CCSprite:createWithSpriteFrameName(iconbg)
        propSpbg:setAnchorPoint(ccp(0,0.5))
        propSpbg:setPosition(ccp(13,backSprie:getContentSize().height/2))
        backSprie:addChild(propSpbg,1)

        local propSp=CCSprite:createWithSpriteFrameName(propIcon)
        local iconScale = iconShowSize/propSp:getContentSize().width
        propSp:setScale(iconScale)
        propSp:setAnchorPoint(ccp(0,0.5))
        propSp:setPosition(ccp(20,backSprie:getContentSize().height/2))
        backSprie:addChild(propSp,2)

        local rStartX = propSp:getPositionX()+propSp:getContentSize().width*iconScale+5 + 30
        -- 名称
        local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(backSprie:getContentSize().width - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
        lbName:setAnchorPoint(ccp(0,1))
        lbName:setPosition(ccp(rStartX,cellHeight-nameSubPosY))
        backSprie:addChild(lbName)
        
        -- 数量
        local pointLb=GetTTFLabel("x"..numStr,lbNameFontSize)
        pointLb:setAnchorPoint(ccp(1,0))
        pointLb:setPosition(ccp(propSp:getContentSize().width-5,5))
        pointLb:setScale(1/iconScale)
        propSp:addChild(pointLb)

        if shelfData.rate>1 then
            -- 倍数背景
            local multipleSp = CCSprite:createWithSpriteFrameName("monthlysignFreeVip.png")
            multipleSp:setAnchorPoint(ccp(0,1))
            multipleSp:setPosition(ccp(0,cellHeight-2))
            backSprie:addChild(multipleSp,1)

            -- 倍数lb
            local numLb=GetBMLabel((shelfData.rate*100).."%",G_FontAlliance)
            numLb:setScale(0.18)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(ccp(multipleSp:getContentSize().width/3,multipleSp:getContentSize().height*2/3))
            numLb:setRotation(-43)
            multipleSp:addChild(numLb,1)
        end

        -- 价格
        local moneyNum = tonumber(shelfData.price)
        -- 兑换方法
        local function exchange()
            if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function buycallback()
                    local function callback(fn,data)
                        self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{namestr.."x"..numStr}),28)
                    end
                alienTechVoApi:requestAlienShopData(3,callback,index,shelfData.shelfIndex)
                end
                local moneyStr
                if shelfData.priceType=="gems" then
                    moneyStr = moneyNum.." "..getlocal("gem")
                else
                    moneyStr = FormatNumber(moneyNum)
                    moneyStr = moneyStr..getlocal("alien_tech_res_name_"..priceTypeId)
                end
                local function buyHandler()
                    if shelfData.priceType=="gems" then
                        if playerVoApi:getGems()>=moneyNum then
                            buycallback()
                        else
                            GemsNotEnoughDialog(nil,nil,moneyNum-playerVoApi:getGems(),self.layerNum+1,moneyNum)
                        end
                    else
                        local hasResNum = alienTechVoApi:getAlienResByType(shelfData.priceType)
                        -- print("hasResNum",priceTypeId,hasResNum,moneyNum)
                        if hasResNum>=moneyNum then
                            buycallback()
                        else
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("resourcelimit"),nil,self.layerNum+1)
                        end
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_shelf_prompt",{moneyStr,(numStr.." "..namestr)}),nil,self.layerNum+1)
            end
        end
        local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,"",self.exchangeBtnLbSize,10)
        exchangeItem:setScale(self.exchangeBtnScale)
        local exchangeBtn=CCMenu:createWithItem(exchangeItem)
        exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        exchangeBtn:setPosition(ccp(rStartX + exchangeItem:getContentSize().width*0.5*0.6+20,35))
        backSprie:addChild(exchangeBtn,1)

        if shelfData.status~=0 then 
            exchangeItem:setEnabled(false)
            tolua.cast(exchangeItem:getChildByTag(10),"CCLabelTTF"):setString(getlocal("soldOut"))
        else
            local moneyPicStr
            local moneyShowStr 
            if shelfData.priceType=="gems" then
                moneyPicStr = "IconGold.png"
                moneyShowStr = moneyNum
            else
                moneyShowStr = FormatNumber(moneyNum)
                moneyPicStr = "alien_mines"..priceTypeId.."_"..priceTypeId..".png"
            end

            -- 货币数label
            local moneyLb = GetTTFLabel(moneyShowStr,G_t5)
            moneyLb:setAnchorPoint(ccp(0,0.5))
            -- 货币图标
            local moneySp = CCSprite:createWithSpriteFrameName(moneyPicStr)
            moneySp:setScale(35/moneySp:getContentSize().height)
            moneySp:setAnchorPoint(ccp(0.5,0.5))

            local moneyBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,1,1),function () end)
            moneyBg:setContentSize(CCSizeMake(moneyLb:getContentSize().width+moneySp:getContentSize().width * 1.5+5,moneySp:getContentSize().height * 1.5))
            moneyBg:setAnchorPoint(ccp(0.5,0.5))
            moneyBg:setPosition(getCenterPoint(exchangeItem))
            moneyBg:setOpacity(0)
            exchangeItem:addChild(moneyBg,1)

            moneyLb:setPosition(ccp(45,moneyBg:getContentSize().height/2))
            moneyBg:addChild(moneyLb,1)

            moneySp:setPosition(ccp(20,moneyBg:getContentSize().height/2))
            moneyBg:addChild(moneySp,1)
        end
    end
end
------------------------夺海奇兵商店---------------------
function allPropDialog:initRaceShopInCell(idx,cellBg)
    local lbNameFontSize,nameSubPosY,desSize2,iconShowSize = 20,30,20,80
    local cellHeight = cellBg:getContentSize().height
    local strPosx = 95
    local itemData = self.curShopItem[idx]
    if itemData then
        if SizeOfTable(itemData.reward)>0 then
            if itemData.reward.id==4745 then
                iconShowSize = 65
            end
            local iconSp,iconScale,iconBgSp = G_getItemIcon(itemData.reward,iconShowSize,nil,nil,nil,nil,nil,nil,nil,nil,iconShowSize)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(ccp(10,cellHeight*0.5))
            cellBg:addChild(iconSp,2)

            if iconBgSp then
                iconBgSp:setScale((80/iconBgSp:getContentSize().height)/iconScale)
            end

            local nameLb = GetTTFLabelWrap(itemData.reward.name.."x"..itemData.reward.num,lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
            nameLb:setAnchorPoint(ccp(0,1))
            nameLb:setPosition(strPosx,cellHeight-nameSubPosY)
            cellBg:addChild(nameLb,2)

            local descMaxH = nameLb:getPositionY() - nameLb:getContentSize().height

            local descStr = getlocal(itemData.reward.desc)
            if itemData.reward.type=="h" and itemData.reward.eType=="s" then
                local soulKey = itemData.reward.key
                local soulNum = heroListCfg[heroCfg.soul2hero[soulKey]].fusion.soul[soulKey]
                soulNum = tonumber(soulNum)
                descStr = getlocal(itemData.reward.desc,{soulNum,itemData.reward.name})
            end
            local descLb = GetTTFLabelWrap(descStr,desSize2,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(strPosx,descMaxH*0.5)
            cellBg:addChild(descLb,2)
            descLb:setColor(G_subTitleColor)

            if descLb:getContentSize().height > descMaxH then
                nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
                descLb:setPosition(strPosx,descMaxH * 0.5+10)
                descLb:setFontSize(desSize2-2)
            end

            local gradeFlag = true
            local numFlag = true
            local priceFlag = true

            local leftNum = nil
            if itemData.num>0 then
                -- 剩余购买数量 = 限购数量 - 已经购买数量
                leftNum = itemData.num-killRaceVoApi:getShopBuyNum(self.useSubTabNum,itemData.key)
                if leftNum<=0 then
                    numFlag = false
                end
            else
                leftNum = getlocal("infinity")
            end
            -- 限购数量
            local buyPermitLb = GetTTFLabel(getlocal("killRace_shop_buy_permit",{leftNum}),G_t11)
            buyPermitLb:setAnchorPoint(ccp(0,0))
            buyPermitLb:setPosition(ccp(iconSp:getPositionX(),10))
            buyPermitLb:setColor(G_ColorServerLocalBlue)
            cellBg:addChild(buyPermitLb)
            if (killRaceVoApi:getNowGrade()<self.useSubTabNum) or (killRaceVoApi:getNowGrade()==self.useSubTabNum and killRaceVoApi:getNowQueue()<itemData.queue) then
                gradeFlag = false -- 段位限制
            end
            if killRaceVoApi:getKCoinNum()<tonumber(itemData.price) then
                priceFlag = false -- 货币不足
            end
            local function buyHandler()
                if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if gradeFlag==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_grade_not_tip",{killRaceVoApi:getGradeName(self.useSubTabNum,itemData.queue)}),28)
                        do return end
                    end
                    if numFlag==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_shop_num_not_tip"),28)
                        do return end
                    end
                    if priceFlag==false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage2101"),28)
                        do return end
                    end
                    local function buyCallBack()
                        G_showRewardTip({itemData.reward},true)
                        G_addPlayerAward(itemData.reward.type,itemData.reward.key,itemData.reward.id,itemData.reward.num)
                        self:curSubTabInfo("race",self.useSubTabNum)
                    end
                    killRaceVoApi:requestShopBuy(buyCallBack,itemData.key,self.useSubTabNum)
                end
            end
            local buyItem = GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",buyHandler)
            -- buyItem:setScale(0.6)
            if gradeFlag==false or numFlag==false or priceFlag==false then
                buyItem:setEnabled(false)
            end
            local menu = CCMenu:createWithItem(buyItem)
            menu:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
            menu:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(menu,6)

            -- k币图标
            local btnCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
            btnCoinSp:setAnchorPoint(ccp(1,0.5))
            btnCoinSp:setPosition(ccp(buyItem:getContentSize().width/2-30,buyItem:getContentSize().height/2))
            btnCoinSp:setScale((buyItem:getContentSize().height-20)/btnCoinSp:getContentSize().height)
            buyItem:addChild(btnCoinSp)

            -- 花费数量
            local priceLb = GetTTFLabel(itemData.price,G_t5)
            priceLb:setAnchorPoint(ccp(0,0.5))
            priceLb:setPosition(ccp(btnCoinSp:getPositionX(),btnCoinSp:getPositionY()))
            priceLb:setScale(1/0.8)
            buyItem:addChild(priceLb)
            if priceFlag==false then
                priceLb:setColor(G_ColorRed)
            end

            if itemData.queue and itemData.queue>0 then
                -- -- 限制购买等级
                local buyLevelLb = GetTTFLabelWrap(killRaceVoApi:getGradeName(self.useSubTabNum,itemData.queue),G_t6,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                buyLevelLb:setAnchorPoint(ccp(0.5,0))
                buyLevelLb:setPosition(ccp(menu:getPositionX(),cellHeight/2))
                cellBg:addChild(buyLevelLb)
                if gradeFlag==false then
                    buyLevelLb:setColor(G_ColorRed)
                end
            end
            local pid = "p"..itemData.reward.id
            local isShow=itemData.reward.type=="p" and propCfg[pid].isShow or false
            if isShow and isShow==1 then
                local function  showDisplayDialog()
                    if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        local sbReward = G_rewardFromPropCfg(pid)
                        local titleStr=getlocal(propCfg[pid].name)
                        local desStr
                        local random = propCfg[pid].isRandom
                        if random and random==1 then
                            desStr=getlocal("database_des1")
                        elseif random and random==0 then
                            desStr=getlocal("database_des2")
                        else
                            desStr=getlocal("database_des3")
                        end
                        bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,{})
                    end
                end
                local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
                touchSp:setTouchPriority(-(self.layerNum-1)*20-2);
                touchSp:setScale(100/touchSp:getContentSize().width)
                touchSp:setAnchorPoint(ccp(1,0));
                touchSp:setPosition(iconSp:getContentSize().width,0)
                touchSp:setOpacity(0)
                iconSp:addChild(touchSp,2)

                local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow2.png")
                fangdajinSp:setAnchorPoint(ccp(1,0))
                fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
                touchSp:addChild(fangdajinSp,2)
            end
        end
    end
end
------------------------军功商店-------------------------
function allPropDialog:initFeatShopInCell(idx,cellBg)
    local lbNameFontSize,nameSubPosY,desSize2 = 20,30,20
    local cellHeight = cellBg:getContentSize().height
    local cellData,strPosx = self.curShopItem[idx],95
    local nameStrTb={}
    for k,v in pairs(cellData.rewardTb) do
        table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
    end
    local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),lbNameFontSize)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(10,cellHeight - 13))
    cellBg:addChild(nameLb)

    local limitLb=GetTTFLabel("("..cellData.curTime.."/"..cellData.maxTime..")",lbNameFontSize)
    limitLb:setAnchorPoint(ccp(0,1))
    limitLb:setPosition(ccp(10+nameLb:getContentSize().width+5,nameLb:getPositionY()))
    cellBg:addChild(limitLb)
    self.featLimitTb[cellData.id]=limitLb

    local award=cellData.rewardTb[1]
    local icon
    local iconSize=100
    icon = G_getItemIcon(award,iconSize)
    if(icon)then
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(10,cellHeight*0.5 - 10))
        cellBg:addChild(icon)
        icon:setScale(80/icon:getContentSize().width)
    end

    local descMaxH = nameLb:getPositionY() - nameLb:getContentSize().height
    local descLb=GetTTFLabelWrap(getlocal(cellData.rewardTb[1].desc),desSize2,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(ccp(strPosx,descMaxH*0.5))
    cellBg:addChild(descLb)
    descLb:setColor(G_subTitleColor)

    if descLb:getContentSize().height > descMaxH then
        nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
        limitLb:setPosition(ccp(limitLb:getPositionX(),nameLb:getPositionY()))
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(desSize2-2)
    end

    local canBuyLb=GetTTFLabel(getlocal("activity_vipRight_can_buy",{math.max(rpShopVoApi:getPersonalMaxBuy(cellData.id) - rpShopVoApi:getPersonalBuy(cellData.id),0)}),lbNameFontSize)
    canBuyLb:setAnchorPoint(ccp(0.5,1))
    cellBg:addChild(canBuyLb)
    self.featBuyLbTb[cellData.id]=canBuyLb

    local coinPrice=cellData.price or 0

    -- 军功币
    local coinIcon=CCSprite:createWithSpriteFrameName("rpCoin.png")
    cellBg:addChild(coinIcon)
    coinIcon:setScale(0.2)
    
    local coinLb=GetTTFLabel(FormatNumber(coinPrice),lbNameFontSize)
    if(playerVoApi:getRpCoin()<coinPrice)then
        coinLb:setColor(G_ColorRed)
    end
    coinLb:setAnchorPoint(ccp(0,0.5))
    cellBg:addChild(coinLb)

    local function onClick(tag,object)
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if(playerVoApi:getRpCoin()<cellData.price)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage14005"),30)
                do return end
            end
            if(tag)then
                self:featBuyItem(tag-self.featTagOffset)
            end
        end
    end
    local btnStr
    if(cellData.curTime>=cellData.maxTime)then
        btnStr=getlocal("soldOut")
    else
        btnStr=getlocal("activity_loversDay_tab2")
    end
    local buyItem = GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",onClick,nil,btnStr,self.exchangeBtnLbSize,518)
    buyItem:setTag(self.featTagOffset+idx)
    buyItem:setScale(self.exchangeBtnScale)
    if(cellData.curTime>=cellData.maxTime or rpShopVoApi:getPersonalBuy(cellData.id)>=rpShopVoApi:getPersonalMaxBuy(cellData.id)) then
        buyItem:setEnabled(false)
    end
    self.featBuyItemTb[cellData.id]=buyItem
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,30))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBg:addChild(buyBtn)

    if canBuyLb:getContentSize().width > buyItem:getContentSize().width * 0.6 then
        canBuyLb:setAnchorPoint(ccp(1,1))
        canBuyLb:setPosition(ccp(self.rTvWidth - 20,cellHeight - 21))
    else
        canBuyLb:setPosition(ccp(buyBtn:getPositionX(),cellHeight - 21))
    end
    coinIcon:setPosition(ccp(buyBtn:getPositionX() -25,cellHeight*0.5))
    coinLb:setPosition(ccp(buyBtn:getPositionX() -5,cellHeight*0.5))

    local selfRank=playerVoApi:getRank()
    if(selfRank<cellData.rank)then
        buyItem:setEnabled(false)
        local totalWidth = cellBg:getContentSize().width
        local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
        mask:setContentSize(CCSizeMake(totalWidth,cellHeight))
        mask:setOpacity(200)
        mask:setPosition(ccp(totalWidth * 0.5,cellHeight * 0.5))
        mask:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBg:addChild(mask)

        local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_lockBg.png",CCRect(24, 24, 4, 4),function ()end)
        titleBg:setPosition(ccp(totalWidth * 0.5,cellHeight* 0.5))
        cellBg:addChild(titleBg)

        local unlockIcon=CCSprite:createWithSpriteFrameName(playerVoApi:getRankIconName(cellData.rank))
        unlockIcon:setPosition(ccp(120,cellHeight * 0.5))
        cellBg:addChild(unlockIcon)

        local unlockDesc=GetTTFLabelWrap(getlocal("rpshop_rankLimit",{getlocal("military_rank_"..cellData.rank)}),24,CCSizeMake(self.rTvWidth - 150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        unlockDesc:setColor(G_ColorRed)
        unlockDesc:setAnchorPoint(ccp(0,0.5))
        unlockDesc:setPosition(ccp(unlockIcon:getPositionX() + 30,unlockIcon:getPositionY()))
        cellBg:addChild(unlockDesc)
         
        titleBg:setContentSize(CCSizeMake(totalWidth,unlockDesc:getContentSize().height+20))
    end
end
------------------------精工商店-------------------------
function allPropDialog:initSeikoShopInCell(idx,cellBg)
    local lbNameFontSize,nameSubPosY,desSize2 = 20,30,20
    local cellHeight = cellBg:getContentSize().height
    local tId,strPosx = "i" .. idx,95
    local reward = self.curShopItem[tId].reward
    local price = self.curShopItem[tId].price
    local item = FormatItem(reward)

    local namestr=item[1].name
    local descStr=getlocal(item[1].desc)
    local propSp=G_getItemIcon(item[1],80,nil,self.layerNum+1)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp,1)

    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setPosition(strPosx,cellHeight-nameSubPosY)
    lbName:setAnchorPoint(ccp(0,1));
    cellBg:addChild(lbName,2)
    
    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local lbDescription=GetTTFLabelWrap(descStr,desSize2,CCSize(self.rTvWidth - 220,0), kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(strPosx,descMaxH*0.5)
    lbDescription:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbDescription,2)
    lbDescription:setColor(G_subTitleColor)

    if lbDescription:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        lbDescription:setPosition(strPosx,descMaxH * 0.5+10)
        lbDescription:setFontSize(desSize2-2)
    end

    local pointSp = CCSprite:createWithSpriteFrameName("icon_awaken_fragment.png")
    pointSp:setScale(0.4)
    cellBg:addChild(pointSp,6)

    local num = price
    local numLb = GetTTFLabel(num,lbNameFontSize)
    numLb:setAnchorPoint(ccp(0,0.5))
    cellBg:addChild(numLb)

    local propKey = heroEquipAwakeShopCfg.buyitem
    local useId   = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
    local useName = getItem(propKey,"p")
    local useNum  = bagVoApi:getItemNumId(useId)

    local function exchange()
        if self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local propKey = heroEquipAwakeShopCfg.buyitem
            local useId   = tonumber(propKey) or tonumber(RemoveFirstChar(propKey))
            local useName = getItem(propKey,"p")
            local useNum  = bagVoApi:getItemNumId(useId)
            if useNum < price then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("sample_prop_name_933")..getlocal("notEnoughNow"),30)
                do return end
            end
            local function buycallback(num)
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if namestr then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)
                        end
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo("seiko",1)
                        end
                    end
                end
                socketHelper:awakeShopBuy(tId,callback,num)
            end

            local costItem = {p={}}
            costItem["p"][""..propKey] = price

            G_showSelectNumNewSDQuick(self.layerNum+1,buycallback,item[1],math.floor(useNum/price),FormatItem(costItem)[1],0.5)
            -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buycallback,getlocal("dialog_title_prompt"),getlocal("equip_shopBuy",{num  .. useName,namestr}),nil,self.layerNum+1)
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize)
    exchangeItem:setScale(self.exchangeBtnScale)
    if useNum < price then
        numLb:setColor(G_ColorRed)
    end
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(exchangeBtn,1)

    numLb:setPosition(ccp(exchangeBtn:getPositionX() -5,cellHeight*0.65))
    pointSp:setPosition(ccp(exchangeBtn:getPositionX() -20,cellHeight*0.65))
end
------------------------异元商店-------------------------
function allPropDialog:initDiffShopInCell(idx,cellBg )
    local lbNameFontSize,nameSubPosY,desSize2 = 20,30,20
    local cellHeight = cellBg:getContentSize().height
    if self.useSubTabNum == 1 then
        local shopVo,strPosx=self.curShopItem[idx],95
        local id=shopVo.id
        local num=shopVo.num or 0
        
        local shopItems=dimensionalWarVoApi:getShopItems()
        local cfg=shopItems[id]
        local rewardTb=FormatItem(cfg.reward)
        local price=cfg.price
        local maxNum=cfg.buynum

        local nameStrTb={}
        for k,v in pairs(rewardTb) do
            table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
        end
        local nameLb=GetTTFLabelWrap(table.concat(nameStrTb, ", "),lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setFontName("Helvetica-bold")
        nameLb:setPosition(ccp(strPosx,cellHeight-nameSubPosY))
        cellBg:addChild(nameLb)

        local limitLb=GetTTFLabel("("..num.."/"..maxNum..")",lbNameFontSize)
        limitLb:setAnchorPoint(ccp(0,1))
        limitLb:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-2))
        cellBg:addChild(limitLb)

        local award=rewardTb[1]
        local iconSize=80
        local icon=G_getItemIcon(award,iconSize,false,self.layerNum)
        if icon then
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(10,cellHeight*0.5))
            cellBg:addChild(icon)
        end

        local descMaxH = nameLb:getPositionY() - nameLb:getContentSize().height
        local descLb=GetTTFLabelWrap(getlocal(rewardTb[1].desc),desSize2,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(strPosx,descMaxH*0.5))
        cellBg:addChild(descLb)
        descLb:setColor(G_subTitleColor)

        if descLb:getContentSize().height > descMaxH then
            nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
            limitLb:setPosition(ccp(limitLb:getPositionX(),nameLb:getPositionY()))
            descLb:setPosition(strPosx,descMaxH * 0.5+10)
            descLb:setFontSize(desSize2-2)
        end

        local priceDescLb=GetTTFLabel(getlocal("serverwar_point"),lbNameFontSize)
        cellBg:addChild(priceDescLb)

        local priceLb=GetTTFLabel(price,lbNameFontSize)
        if(dimensionalWarVoApi:getPoint()<price)then
            priceLb:setColor(G_ColorRed)
        end
        cellBg:addChild(priceLb)

        local function onClick(tag,object)
            if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local shopVo=self.curShopItem[idx]
                local id=shopVo.id
                local num=shopVo.num or 0
                if(num>=maxNum)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_buy_num_full"),30)
                    do return end
                end
                if(dimensionalWarVoApi:getPoint()<price)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_point_not_enough"),30)
                    do return end
                end
                self:diffBuyItem(shopVo)
            end
        end
        local buyItem = GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",onClick,nil,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize)
        buyItem:setTag(idx)
        buyItem:setScale(self.exchangeBtnScale)
        if num>=maxNum then
            buyItem:setEnabled(false)
        end
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,30))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBg:addChild(buyBtn)

        priceDescLb:setPosition(ccp(buyBtn:getPositionX(),cellHeight*0.75))
        priceLb:setPosition(ccp(buyBtn:getPositionX(),cellHeight*0.55))
    else
        local width=(self.rTvWidth - 10) * 0.65
        local height=cellHeight
        local color=G_ColorWhite
        local time,round,message=0,0,""
        local type,index
        local index=idx

        local vo=self.curShopItem[index]
        if vo==nil then
            do return end
        end
        message=vo.message
        color=vo.color
        time=vo.time
        type=vo.type
        round=vo.round

        local timeStr=""
        if type==1 then
            timeStr=G_getDataTimeStr(time)
        else
            timeStr=G_getDataTimeStr(time,nil,true).." "..getlocal("dimensionalWar_round",{round})
        end
        local timeLabel=GetTTFLabel(timeStr,lbNameFontSize)
        timeLabel:setAnchorPoint(ccp(0,0.5))
        timeLabel:setPosition(ccp(10,height*0.5))
        cellBg:addChild(timeLabel,1)

        local textLabel=GetTTFLabelWrap(message,lbNameFontSize,CCSizeMake(width,height),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0,0.5))
        textLabel:setPosition(ccp(self.rTvWidth*0.35,height*0.5))
        cellBg:addChild(textLabel,1)

        timeLabel:setColor(color)
        textLabel:setColor(color)

        if idx == 1 then
            local headSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function() end)
            headSprie:setContentSize(CCSizeMake(self.rTvWidth, 38))
            headSprie:ignoreAnchorPointForPosition(false)
            headSprie:setAnchorPoint(ccp(0.5,0))
            headSprie:setIsSallow(false)
            headSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            headSprie:setPosition(ccp(self.rTvWidth*0.5,cellHeight + 2))
            cellBg:addChild(headSprie,1)

            local timeLb=GetTTFLabel(getlocal("alliance_event_time"),lbNameFontSize)
            timeLb:setPosition(self.rTvWidth*0.15,headSprie:getContentSize().height*0.5)
            timeLb:setAnchorPoint(ccp(0.5,0.5))
            headSprie:addChild(timeLb,2)
            timeLb:setColor(G_ColorGreen2)

            local recordLb=GetTTFLabel(getlocal("serverwar_point_record"),lbNameFontSize)
            recordLb:setPosition(self.rTvWidth*0.65,headSprie:getContentSize().height*0.5)
            recordLb:setAnchorPoint(ccp(0.5,0.5))
            headSprie:addChild(recordLb,2)
            recordLb:setColor(G_ColorGreen2)
        end
    end
end
------------------------远征商店-------------------------
function allPropDialog:initExpeShopInCell(idx,cellBg )
    local lbNameFontSize,nameSubPosY,desSize2 = 20,30,20
    local cellHeight = cellBg:getContentSize().height
    local itemType,strPosx = Split(self.curShopItem[idx][1],"_")[1],95
    -- local propIcon=""
    local namestr=""
    local descStr=""
    local propSp=""
    local hid=""
    if itemType=="props" then
        local pid = Split(self.curShopItem[idx][1],"_")[2]
        -- propIcon=propCfg[pid].icon
        namestr=getlocal(propCfg[pid].name).."×"..self.curShopItem[idx][2]
        descStr=getlocal(propCfg[pid].description)
        local num = self.curShopItem[idx][2]
        local name,pic,desc,id,index,eType,equipId,bgname=getItem(pid,"p")
        local item = {name=name,num=num,pic=pic,desc=desc,id=id,type="p",index=index,key=pid,eType=eType,equipId=equipId,iconbg=bgname}
        propSp=G_getItemIcon(item,100,true,self.layerNum+1)
        propSp:setScale(80/propSp:getContentSize().width)
        -- print("----dmj----pid:"..pid)
    elseif itemType=="hero" then
        local sid = Split(self.curShopItem[idx][1],"_")[2]
        hid = heroVoApi:getSoulHid(sid)
        local num = self.curShopItem[idx][2]
        local function showSoulInfo( ... )
            local heroPic = heroListCfg[heroCfg.soul2hero[sid]].heroIcon
            local item = {pic=heroPic,name=heroVoApi:getHeroSoulName(hid),num=num,desc=heroVoApi:getHeroDes(hid),type="h",key=sid,eType="e"}
            propInfoDialog:create(sceneGame,item,self.layerNum+1,true)
        end

        propSp=heroVoApi:getHeroIcon(hid,nil,nil,showSoulInfo)
        propSp:setScale(80/150)

        namestr=heroVoApi:getHeroSoulName(hid).."×"..self.curShopItem[idx][2]
        descStr=heroVoApi:getHeroDes(hid)
    elseif itemType=="equip" then
        local eid = Split(self.curShopItem[idx][1],"_")[2]
        local num = self.curShopItem[idx][2]

        local name,pic,desc,id,index,eType,equipId,bgname=getItem(eid,"f")
        local item = {name=name,num=num,pic=pic,desc=desc,id=id,type="f",index=index,key=eid,eType=eType,equipId=equipId,iconbg=bgname}
        propSp=G_getItemIcon(item,100,true,self.layerNum+1)
        propSp:setScale(80/propSp:getContentSize().width)
        namestr=name .. "×"..num
        descStr=getlocal(desc)
    end
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    cellBg:addChild(propSp,1)
    propSp:setTouchPriority(-(self.layerNum-1)*20-2)

    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setPosition(strPosx,cellHeight-nameSubPosY)
    lbName:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbName,2)
    
    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local lbDescription=GetTTFLabelWrap(descStr,desSize2,CCSize(self.rTvWidth - 220,0), kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(strPosx,descMaxH*0.5)
    lbDescription:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbDescription,3)
    lbDescription:setColor(G_subTitleColor)

    if lbDescription:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        lbDescription:setPosition(strPosx,descMaxH * 0.5+10)
        lbDescription:setFontSize(desSize2-2)
    end

    local useNum = self.curShopItem[idx][3]
    local numLb = GetTTFLabel(useNum,lbNameFontSize)
    numLb:setAnchorPoint(ccp(0,0.5))
    cellBg:addChild(numLb,4)

    local pointSp = CCSprite:createWithSpriteFrameName("expeditionPoint.png")
    pointSp:setScale(0.4)
    cellBg:addChild(pointSp,5)

    local function exchange()
        if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function buycallback()
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if self == nil or self.curShopItem == nil then
                            do return end
                        end
                        if itemType=="hero" then
                            local sid = Split(self.curShopItem[idx][1],"_")[2]
                            local snum=self.curShopItem[idx][2]
                            local hData={h={}}
                            hData.h[sid]=snum
                            local heroTb=FormatItem(hData)
                            if heroTb and heroTb[1] then
                                 local hero=heroVoApi:getHeroByHid(hid)
                                local heroIsExist = true
                                if hero==nil then
                                    heroIsExist = false
                                 end
                                G_recruitShowHero(2,heroTb[1],self.layerNum+1,heroIsExist,snum)
                                heroVoApi:addSoul(sid,snum)
                            end
                        elseif itemType=="equip" then
                            local eid = Split(self.curShopItem[idx][1],"_")[2]
                            G_addPlayerAward("f",eid,nil,self.curShopItem[idx][2])
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)
                        else
                            local pid = Split(self.curShopItem[idx][1],"_")[2]
                            bagVoApi:addBag(tonumber(RemoveFirstChar(pid)),self.curShopItem[idx][2])

                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)
                        end

                        expeditionVoApi:addBuy(idx)
                        local point=expeditionVoApi:getPoint()-self.curShopItem[idx][3]
                        expeditionVoApi:setPoint(point)
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo("expe",1)
                        end
                    end
                end
                socketHelper:expeditionBuy(idx,self.curShopItem[idx][1],self.curShopItem[idx][2],callback)
            end

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buycallback,getlocal("dialog_title_prompt"),getlocal("expeditionBuy",{useNum,namestr}),nil,self.layerNum+1)
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize,101)
    exchangeItem:setScale(self.exchangeBtnScale)
    if expeditionVoApi:getPoint() < useNum then
        numLb:setColor(G_ColorRed)
    end

    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(exchangeBtn,1)
    numLb:setPosition(ccp(exchangeBtn:getPositionX() -5,cellHeight*0.65))
    pointSp:setPosition(ccp(exchangeBtn:getPositionX() -30,cellHeight*0.65))

    if expeditionVoApi:isSoldOut(idx)==true then
        exchangeItem:setEnabled(false)
        local function nilFun( ... )
         
        end
        local cellBgWidth = cellBg:getContentSize().width
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",  CCRect(10, 10, 1, 1),nilFun)
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
        local rect=CCSizeMake(cellBgWidth,cellHeight)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(200)
        touchDialogBg:setPosition(getCenterPoint(cellBg))
        cellBg:addChild(touchDialogBg,10)


        local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_lockBg.png",CCRect(24, 24, 4, 4),nilFun)
        titleBg:setPosition(ccp(cellBgWidth*0.5,cellHeight*0.5))
        cellBg:addChild(titleBg,11)
    
        local unlockDesc=GetTTFLabelWrap(getlocal("soldOut"),28,CCSizeMake(cellBgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        unlockDesc:setColor(G_ColorRed)
        unlockDesc:setPosition(ccp(cellBgWidth*0.5,cellHeight*0.5))
        cellBg:addChild(unlockDesc,12)

        titleBg:setContentSize(CCSizeMake(cellBgWidth,unlockDesc:getContentSize().height+20))
    end
end
------------------------军演商店-------------------------
function allPropDialog:initDrillShopInCell(idx,cellBg)
    local lbNameFontSize,desSize2 = 20,20
    local cellHeight = cellBg:getContentSize().height
    local itemType,strPosx = Split(self.curShopItem[idx][1],"_")[1],95

    local propIcon=""
    local namestr=""
    local descStr=""
    local propSp=""
    local hid=""
    if itemType=="props" then
        local pid = Split(self.curShopItem[idx][1],"_")[2]
        propIcon=propCfg[pid].icon
        namestr=getlocal(propCfg[pid].name).."×"..self.curShopItem[idx][2]
        descStr=getlocal(propCfg[pid].description)
        local num = self.curShopItem[idx][2]
        local name,pic,desc,id,index,eType,equipId,bgname=getItem(pid,"p")
        local item = {name=name,num=num,pic=pic,desc=desc,id=id,type="p",index=index,key=pid,eType=eType,equipId=equipId,iconbg=bgname}
        propSp=G_getItemIcon(item,100,true,self.layerNum+1)
        propSp:setScale(0.8)
    elseif itemType=="hero" then
        local sid = Split(self.curShopItem[idx][1],"_")[2]
        hid = heroVoApi:getSoulHid(sid)
        local num = self.curShopItem[idx][2]

        local function showSoulInfo( ... )
            local heroPic = heroListCfg[heroCfg.soul2hero[sid]].heroIcon
            local item = {pic=heroPic,name=heroVoApi:getHeroSoulName(hid),num=num,desc=heroVoApi:getHeroDes(hid),type="h",key=sid,eType="e"}
            propInfoDialog:create(sceneGame,item,self.layerNum+1,true)
        end
        propSp=heroVoApi:getHeroIcon(hid,nil,nil,showSoulInfo)
        propSp:setScale(80/150)

        namestr=heroVoApi:getHeroSoulName(hid).."×"..num
        descStr=heroVoApi:getHeroDes(hid)
    elseif itemType=="equip" then
        local eid = Split(self.curShopItem[idx][1],"_")[2]
        local num = self.curShopItem[idx][2]

        local name,pic,desc,id,index,eType,equipId,bgname=getItem(eid,"f")
        local item = {name=name,num=num,pic=pic,desc=desc,id=id,type="f",index=index,key=eid,eType=eType,equipId=equipId,iconbg=bgname}
        propSp=G_getItemIcon(item,100,true,self.layerNum+1)
        propSp:setScale(0.8)
        namestr=name .. "×"..num
        descStr=getlocal(desc)
    end
    -- propSp:setScale(0.8)
    propSp:setAnchorPoint(ccp(0,0.5))
    propSp:setPosition(ccp(10,cellHeight*0.5))
    propSp:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBg:addChild(propSp,1)

    local lbName=GetTTFLabelWrap(namestr,lbNameFontSize,CCSizeMake(self.rTvWidth-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setPosition(strPosx,cellHeight-30)
    lbName:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbName,2)
    
    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height
    local lbDescription=GetTTFLabelWrap(descStr,desSize2,CCSize(self.rTvWidth - 220,0), kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    lbDescription:setPosition(strPosx,descMaxH*0.5)
    lbDescription:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbDescription,2)
    lbDescription:setColor(G_subTitleColor)

    if lbDescription:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        lbDescription:setPosition(strPosx,descMaxH * 0.5+10)
        lbDescription:setFontSize(desSize2-2)
    end

    local useNum = self.curShopItem[idx][3]
    local numLb = GetTTFLabel(useNum,lbNameFontSize)
    numLb:setAnchorPoint(ccp(0,0.5))
    cellBg:addChild(numLb)

    local pointSp = CCSprite:createWithSpriteFrameName("icon_medal_sports.png")
    pointSp:setScale(0.5)
    cellBg:addChild(pointSp)

    local function exchange()
        if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function buycallback()
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if self == nil or self.curShopItem == nil then
                            do return end
                        end
                        if itemType=="hero" then
                            local sid = Split(self.curShopItem[idx][1],"_")[2]
                            local snum=self.curShopItem[idx][2]
                            local hData={h={}}
                            hData.h[sid]=snum
                            local heroTb=FormatItem(hData)
                            if heroTb and heroTb[1] then
                                 local hero=heroVoApi:getHeroByHid(hid)
                                local heroIsExist = true
                                if hero==nil then
                                    heroIsExist = false
                                 end
                                G_recruitShowHero(2,heroTb[1],self.layerNum+1,heroIsExist,snum)
                                heroVoApi:addSoul(sid,snum)
                            end
                        elseif itemType=="equip" then
                            local eid = Split(self.curShopItem[idx][1],"_")[2]
                            G_addPlayerAward("f",eid,nil,self.curShopItem[idx][2])
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)
                        else
                            local pid = Split(self.curShopItem[idx][1],"_")[2]
                            bagVoApi:addBag(tonumber(RemoveFirstChar(pid)),self.curShopItem[idx][2])

                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionBuySuccess",{namestr}),30)
                        end

                        arenaVoApi:addBuy(idx)
                        local point=arenaVoApi:getPoint()-self.curShopItem[idx][3]
                        arenaVoApi:setPoint(point)
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo("drill",1)
                        end
                    end
                end
                socketHelper:shamBattleBuy(idx,self.curShopItem[idx][1],self.curShopItem[idx][2],callback)
            end

            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buycallback,getlocal("dialog_title_prompt"),getlocal("expeditionBuy",{useNum,namestr}),nil,self.layerNum+1)
        end
    end
    local exchangeItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",exchange,nil,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize)
    exchangeItem:setScale(self.exchangeBtnScale)
    -- print("arenaVoApi:getPoint() < useNum=====>>>>",arenaVoApi:getPoint() , useNum)
    local selfPoint =  arenaVoApi:getPoint() or 0
    if selfPoint < useNum then
        numLb:setColor(G_ColorRed)
    end
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    exchangeBtn:setPosition(ccp(self.rTvWidth - exchangeItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    cellBg:addChild(exchangeBtn,1)
    numLb:setPosition(ccp(exchangeBtn:getPositionX()-8,cellHeight*0.65))
    pointSp:setPosition(ccp(exchangeBtn:getPositionX() -30,cellHeight*0.65))


    if arenaVoApi:isSoldOut(idx)==true then
       exchangeItem:setEnabled(false)
       local cellBgWidth = cellBg:getContentSize().width
       local function nilFun( ... )
         
       end
       local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",  CCRect(10, 10, 1, 1),nilFun)
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
        touchDialogBg:setContentSize(CCSizeMake(cellBgWidth,cellHeight))
        touchDialogBg:setOpacity(200)
        touchDialogBg:setPosition(cellBgWidth*0.5,cellHeight*0.5)
        cellBg:addChild(touchDialogBg,3)
    
        local unlockDesc=GetTTFLabelWrap(getlocal("soldOut"),28,CCSizeMake(self.rTvWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        unlockDesc:setColor(G_ColorRed)
        unlockDesc:setPosition(cellBgWidth*0.5,cellHeight*0.5)
        cellBg:addChild(unlockDesc,5)

        local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_lockBg.png",CCRect(24, 24, 4, 4),nilFun)
        titleBg:setContentSize(CCSizeMake(cellBgWidth, unlockDesc:getContentSize().height+20))
        titleBg:setPosition(ccp(cellBgWidth*0.5,cellHeight*0.5))
        cellBg:addChild(titleBg,4)
    end
end
------------------------军团商店-------------------------
function allPropDialog:initArmyShopInCell(idx,cellBg)
    local lbNameFontSize,strPosx = 20,95
    local cellHeight = cellBg:getContentSize().height
    local cellData=self.curShopItem[idx]
    local nameStrTb={}
    for k,v in pairs(cellData.rewardTb) do
        table.insert(nameStrTb,v.name.." x"..FormatNumber(v.num))
    end
    local nameLb=GetTTFLabel(table.concat(nameStrTb, ", "),lbNameFontSize)
    nameLb:setFontName("Helvetica-bold")
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(strPosx,cellHeight-30))
    cellBg:addChild(nameLb)

    local limitLb=GetTTFLabel("("..cellData.curTime.."/"..cellData.maxTime..")",lbNameFontSize)
    limitLb:setFontName("Helvetica-bold")
    limitLb:setAnchorPoint(ccp(0,1))
    limitLb:setPosition(ccp(2+nameLb:getContentSize().width+5 + nameLb:getPositionX(),nameLb:getPositionY()))
    cellBg:addChild(limitLb)

    local award=cellData.rewardTb[1]
    local icon
    local iconSize=100
    icon = G_getItemIcon(award,iconSize)
    if(icon)then
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(ccp(10,cellHeight*0.5))
        cellBg:addChild(icon)
        icon:setScale(80/icon:getContentSize().width)
    end

    local descMaxH = nameLb:getPositionY() - nameLb:getContentSize().height
    local descLb=GetTTFLabelWrap(getlocal(cellData.rewardTb[1].desc),20,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setColor(G_subTitleColor)
    descLb:setPosition(ccp(strPosx,descMaxH*0.5))
    cellBg:addChild(descLb)

    if descLb:getContentSize().height > descMaxH then
        nameLb:setPosition(strPosx,nameLb:getPositionY()+10)
        limitLb:setPosition(ccp(limitLb:getPositionX(),nameLb:getPositionY()))
        descLb:setPosition(strPosx,descMaxH * 0.5+10)
        descLb:setFontSize(18)
    end

    if limitLb:getPositionX() + limitLb:getContentSize().width > strPosx + self.rTvWidth - 220 then
        limitLb:setPosition(ccp(strPosx,nameLb:getPositionY()))
        nameLb:setPosition(ccp(strPosx,limitLb:getPositionY()+limitLb:getContentSize().height + 5))
    end

    local priceDescLb   

    local costPrice = cellData.price
    local priceLb=GetTTFLabel(costPrice,lbNameFontSize)
    if self.useSubTabNum == 3 then--军团海域商店消耗“公海币”
        priceDescLb=GetTTFLabel(getlocal("allianceDomain_money"),lbNameFontSize)
        if(allianceDomainVoApi:getMoney()<cellData.price)then
            priceLb:setColor(G_ColorRed)
        end
    else
        priceDescLb=GetTTFLabel(getlocal("alliance_contribution"),lbNameFontSize)
        if(allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())<costPrice)then
            priceLb:setColor(G_ColorRed)
        end
    end
    cellBg:addChild(priceDescLb)
    cellBg:addChild(priceLb)

    local function onClick(tag,object)
        if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            require "luascript/script/config/gameconfig/allianceShopCfg"
            if(allianceVoApi:getJoinTime()>=base.serverTime-allianceShopCfg.cdTime)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_errorNewmemberCD",{allianceShopCfg.cdTime/3600}),30)
                do return end
            end
            if self.useSubTabNum == 3 then
                if(allianceDomainVoApi:getMoney()<cellData.price)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_moneyNotEnough"),30)
                    do return end
                end
            else
                if self.useSubTabNum == 2 and (cellData.userBuy>=cellData.maxPTime)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_errorHasBuy"),30)
                    do return end
                end

                if(allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())<cellData.price)then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_donateNotEnough"),30)
                    do return end
                end
            end

            if(tag)then
                local bix=tag-self.tagOffset
                local cellData=self.curShopItem[bix]
                local canMaxNum=cellData.maxTime-cellData.curTime
                local hasCoinNum=(self.useSubTabNum==3) and allianceDomainVoApi:getMoney() or allianceMemberVoApi:getCanUseDonate(playerVoApi:getUid())
                local hasNum=math.floor(hasCoinNum/cellData.price)
                canMaxNum=math.min(hasNum, canMaxNum)

                local function calFun(bix,num)
                    if self.useSubTabNum == 2 then
                        self:buyItem2(bix,num)
                    else    
                        self:buyItem(bix,num)
                    end
                end

                local function buyNumProps(num)
                  calFun(bix, num)
                end
                if base.youhuaSwitch == 1 and self.useSubTabNum~=2 then
                    local cost = {num=cellData.price}
                    if self.useSubTabNum==3 then
                        cost.name=getlocal("allianceDomain_money")
                        cost.pic = "aD_money_icon.png"
                        cost.scale = 0.4
                    else
                        cost.name=getlocal("alliance_contribution")
                    end
                    G_showSelectNumNewSDQuick(self.layerNum+1, buyNumProps,award,canMaxNum,cost,cost.scale)
                else
                    calFun(bix, 1)
                end
            end
        end
    end
    local buyItem = GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",onClick,nil,getlocal("activity_loversDay_tab2"),self.exchangeBtnLbSize)
    buyItem:setTag(self.tagOffset+idx)
    buyItem:setScale(self.exchangeBtnScale)
    if cellData.curTime>=cellData.maxTime then
        buyItem:setEnabled(false)
    end
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBg:addChild(buyBtn)

    buyBtn:setPosition(ccp(self.rTvWidth - buyItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,30))
    priceDescLb:setPosition(ccp(buyBtn:getPositionX(),cellHeight*0.75))
    priceLb:setPosition(ccp(buyBtn:getPositionX(),cellHeight*0.55))

    if self.useSubTabNum == 1 then
        local selfLv=allianceVoApi:getSelfAlliance().level
        if(selfLv<cellData.lv)then
            buyItem:setEnabled(false)
            local cellWidth = cellBg:getContentSize().width
            local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
            mask:setContentSize(CCSizeMake(cellWidth,cellHeight))
            mask:setOpacity(200)
            mask:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            mask:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(mask,2)

            local unlockDesc=GetTTFLabelWrap(getlocal("alliance_skillUnlockLv",{cellData.lv}),28,CCSizeMake(self.rTvWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            unlockDesc:setColor(G_ColorRed)
            unlockDesc:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            cellBg:addChild(unlockDesc,3)

            local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_lockBg.png",CCRect(24, 24, 4, 4),function ()end)
            titleBg:setContentSize(CCSizeMake(cellWidth,unlockDesc:getContentSize().height+20))
            titleBg:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            cellBg:addChild(titleBg,2)
        end
    elseif self.useSubTabNum == 3 then
        local selfLv=0
        local mainBaseVo = allianceDomainVoApi:getBuildiingVoByBId("b1")
        if mainBaseVo then
            selfLv = mainBaseVo.level
        end
        if(selfLv<cellData.lv)then
            buyItem:setEnabled(false)
            local cellWidth = cellBg:getContentSize().width
            local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
            mask:setContentSize(CCSizeMake(cellWidth,cellHeight))
            mask:setOpacity(200)
            mask:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            mask:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(mask,2)

            local unlockDesc=GetTTFLabelWrap(getlocal("allianceDomain_shop_need_lv",{cellData.lv}),28,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            unlockDesc:setColor(G_ColorRed)
            unlockDesc:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            cellBg:addChild(unlockDesc,3)

            local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_lockBg.png",CCRect(24, 24, 4, 4),function ()end)
            titleBg:setContentSize(CCSizeMake(cellWidth,unlockDesc:getContentSize().height+20))
            titleBg:setPosition(ccp(cellWidth*0.5,cellHeight*0.5))
            cellBg:addChild(titleBg,2)
        end
    end
end
------------------------钻石商店-------------------------
function allPropDialog:initGemsShopInCell(idx,cellBg)
    local lbNameFontSize = 20
    local cellHeight = cellBg:getContentSize().height
    local tabItem,strPosx = self.curShopItem,95
    local lbName=GetTTFLabelWrap(getlocal(tabItem[idx].name),lbNameFontSize,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    lbName:setPosition(strPosx,cellHeight-30)
    lbName:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbName,2)

    local pid="p"..tabItem[idx].sid
    local prop=propCfg[pid]
    local item = {p={}}
    item["p"][pid] = 0
    local data = FormatItem(item)[1]
    local sprite
    if data then
        sprite = G_getItemIcon(data,100,false)
    end
    sprite:setAnchorPoint(ccp(0,0.5));
    sprite:setPosition(ccp(10,cellHeight*0.5))
    sprite:setScale(80/sprite:getContentSize().width)
    cellBg:addChild(sprite,2)
    
    local descMaxH = lbName:getPositionY() - lbName:getContentSize().height

    local lbDescription=GetTTFLabelWrap(getlocal(tabItem[idx].description),20,CCSizeMake(self.rTvWidth - 220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lbDescription:setPosition(strPosx,descMaxH * 0.5)
    lbDescription:setAnchorPoint(ccp(0,0.5));
    lbDescription:setColor(G_subTitleColor)
    cellBg:addChild(lbDescription,2)

    if lbDescription:getContentSize().height > descMaxH then
        lbName:setPosition(strPosx,lbName:getPositionY()+10)
        lbDescription:setPosition(strPosx,descMaxH * 0.5+10)
        lbDescription:setFontSize(18)
    end
   
    local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png");
    cellBg:addChild(gemIcon,2)

    local costNum = tabItem[idx].gemCost
    local lbPrice=GetTTFLabel(costNum,lbNameFontSize)
    
    lbPrice:setAnchorPoint(ccp(0,0.5));
    cellBg:addChild(lbPrice,2)
   
    local activeName
    if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and pid=="p1")then
        activeName="medal"
    end
    
    local function touch1(tag,buyNum)
        local pid="p"..tag
        local prop2=propCfg[pid]
        local function touchBuy()
            local function callbackBuyprop(fn,data)
                if base:checkServerData(data)==true then
                    --统计购买物品
                    statisticsHelper:buyItem(pid,prop2.gemCost,buyNum,prop2.gemCost)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("buyPropPrompt",{getlocal(prop2.name)}),28)
                    if self and self.curSubTabInfo then
                        self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                    end
                end
            end
            socketHelper:buyProc(tag,callbackBuyprop,buyNum,activeName)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end


        local totalCost = tonumber(prop2.gemCost) * buyNum
        if(acMedalVoApi and activityVoApi:isStart(acMedalVoApi:getAcVo()) and pid=="p1")then
            totalCost = totalCost*acMedalVoApi:getAcVo().discount
        end
        if playerVo.gems<totalCost then
            local num=totalCost - playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{totalCost,playerVo.gems,num}),nil,self.layerNum+1)
        else
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_limitdiscount_buyPropTip",{totalCost,buyNum,getlocal(prop2.name)}),nil,self.layerNum+1)
        end
    end

    local function buyProp(tag,object)
        if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function buyNumProps(num)
              touch1(tag,num)
            end
            if base.youhuaSwitch == 1 then
                local pid="p"..tag
                local prop1=propCfg[pid]
                local itemData={p={}}
                itemData.p[pid]=1
                local itemTb=FormatItem(itemData,false)
                -- smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,itemTb[1],costTb,buyNumProps,99)
                local cost = {pic="IconGold.png",num=prop1.gemCost}
                G_showSelectNumNewSDQuick(self.layerNum+1, buyNumProps,itemTb[1],99,cost)
                -- smallDialog:showBuyPropsDialogWithSlider(self.layerNum+1,itemTb[1],costTb,buyNumProps,99)
            else
                buyNumProps(1)
            end
        end
    end
    
    local menuItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",buyProp,tabItem[idx].sid,getlocal("buy"),self.exchangeBtnLbSize,100)
    menuItem:setScale(self.exchangeBtnScale)
    if playerVoApi:getGems() < costNum then
        lbPrice:setColor(G_ColorRed)
    end
    local menu3=CCMenu:createWithItem(menuItem);
    menu3:setPosition(ccp(self.rTvWidth - menuItem:getContentSize().width*0.5*0.6 - self.exchangeBtnDiffX,self.exchangeBtnDiffY))
    gemIcon:setPosition(ccp(menu3:getPositionX() -20,cellHeight*0.65))
    lbPrice:setPosition(ccp(menu3:getPositionX() -5,cellHeight*0.65))

    if activeName and activeName == "medal" then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
        spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(lbPrice:getPositionX()+lbPrice:getContentSize().width/2-10,lbPrice:getPositionY()))
        cellBg:addChild(lineSp,2)
        lineSp:setColor(G_ColorRed)
        lineSp:setScaleX(1.3)

        local gemIcon2=CCSprite:createWithSpriteFrameName("IconGold.png");
        gemIcon2:setPosition(ccp(gemIcon:getPositionX(),gemIcon:getPositionY()+30));
        cellBg:addChild(gemIcon2,2)

        local lbPrice2=GetTTFLabel(math.floor(costNum*acMedalVoApi:getAcVo().discount),G_t11)
        lbPrice2:setPosition(lbPrice:getPositionX(),lbPrice:getPositionY()+30)
        lbPrice2:setAnchorPoint(ccp(0,0.5));
        cellBg:addChild(lbPrice2,2)
    end

    menu3:setTouchPriority(-(self.layerNum-1)*20-2);
    cellBg:addChild(menu3,6)

    local btnTb={}
    table.insert(btnTb,{name=getlocal("buy"),tag=tabItem[idx].sid,callback=buyProp})
    local isShow=propCfg[pid].isShow
    if isShow and isShow==1 then
        local function  showDisplayDialog()
            if self and self.rTv and self.rTv:getScrollEnable()==true and self.rTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local sbReward = G_rewardFromPropCfg(pid)
                local titleStr=getlocal(propCfg[pid].name)
                local desStr
                local random = propCfg[pid].isRandom
                if random and random==1 then
                  desStr=getlocal("database_des1")
                elseif random and random==0 then
                  desStr=getlocal("database_des2")
                else
                  desStr=getlocal("database_des3")
                end
                bagVoApi:showPropDisplaySmallDialog(self.layerNum+1,sbReward,titleStr,desStr,btnTb)
            end
        end
       local touchSp=LuaCCSprite:createWithSpriteFrameName("datebaseShow1.png",showDisplayDialog)
       touchSp:setTouchPriority(-(self.layerNum-1)*20-2);
       touchSp:setScale(80/touchSp:getContentSize().width)
       touchSp:setIsSallow(false)
       touchSp:setAnchorPoint(ccp(0,0.5));
       touchSp:setPosition(10,cellHeight/2)
       touchSp:setOpacity(0)
       cellBg:addChild(touchSp,2)

       local fangdajinSp=CCSprite:createWithSpriteFrameName("datebaseShow3.png")
       fangdajinSp:setAnchorPoint(ccp(1,0))
       fangdajinSp:setPosition(touchSp:getContentSize().width-5,5)
       touchSp:addChild(fangdajinSp,2)
    end
end

function allPropDialog:buyItemForSuperEquip(index)
    local item=self.curShopItem[index]
    if(item)then
        local rewardTb=FormatItem(item.reward)
        local buyNum = superEquipVoApi:getShopItemBuyNum(item.key)
        local limitNum,costType = superEquipVoApi:getShopItemLimit(item.key) --单日兑换数量存在上限值
        if buyNum < limitNum then
            local cost,gemCost = superEquipVoApi:getShopItemPrice(item.key,buyNum)
            local maxBuyNum = limitNum - buyNum
            if gemCost and gemCost > 0 and playerVoApi:getGems()< gemCost then
                    GemsNotEnoughDialog(nil,nil,gemCost-playerVoApi:getGems(),self.layerNum+1,gemCost)
                    do return end
            end

            if gemCost and gemCost > 0 then
                maxBuyNum = math.min(maxBuyNum,math.floor(playerVoApi:getGems()/gemCost))
            end

            if cost then
                cost = FormatItem(cost)
                cost = cost[1]
                local hadNum
                if cost.type == "u" and cost.key == "r4" then
                    hadNum = playerVoApi:getR4()
                else
                    hadNum = bagVoApi:getItemNumId(cost.id)
                end
                if(hadNum<cost.num)then
                    if cost.type == "u" and cost.key == "r4" then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourcelimit"),30)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
                    end
                    do return end
                end
                local canBuyNum = math.floor(hadNum/cost.num)
                if maxBuyNum > canBuyNum then
                    maxBuyNum = canBuyNum
                end
            end
            
            if maxBuyNum > 0 then
                local sureBuyNum = 0
                local function callback()
                    if sureBuyNum > 0 then
                        --前端同步消耗
                        if gemCost and gemCost > 0 and playerVoApi:getGems() >= gemCost * sureBuyNum then
                            local diffGems = playerVoApi:getGems()-gemCost * sureBuyNum
                            playerVoApi:setValue("gems",diffGems)
                        end
                        if cost and cost.num > 0 then
                            if cost.type == "u" and cost.key == "r4" then
                                local hadNum = playerVoApi:getR4()
                                if hadNum >= cost.num * sureBuyNum then
                                    playerVoApi:useResource(0,0,0,(cost.num * sureBuyNum),0,0)
                                end
                            else
                                local hadNum = bagVoApi:getItemNumId(cost.id)
                                if hadNum >= cost.num* sureBuyNum then
                                    bagVoApi:useItemNumId(cost.id,cost.num* sureBuyNum)
                                end
                            end
                        end
                        --前端同步兑换道具
                        if(rewardTb and rewardTb[1])then
                            local reward=rewardTb[1]
                            reward.num = reward.num * sureBuyNum
                            if reward.type == "p" then
                                G_addPlayerAward(reward.type,reward.key,reward.id,reward.num)
                                G_showRewardTip(rewardTb, true)
                            elseif reward.type == "se2" then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),30)
                            end
                        end
                    end
                    self:refreshShopInfo(self.curShopType,self.useSubTabNum)
                end
                
                local function sureToBuy(num)
                    local function onConfirm()
                        superEquipVoApi:shopExchange(item.key,num,callback)
                    end
                    local costStr=cost.name.." x"..FormatNumber(cost.num * num)
                    if(gemCost and gemCost>0)then
                        costStr=costStr..","..getlocal("gem").." x"..FormatNumber(gemCost * num)
                    end
                    local str=getlocal("accessory_buy_confirm",{costStr,rewardTb[1].name.." x"..FormatNumber(rewardTb[1].num * num)})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
                    sureBuyNum = num
                end
                if item.bulkbuy == 1 then
                    local costItem2 = nil
                    if gemCost and gemCost > 0 then
                        costItem2 = {pic="IconGold.png", num=gemCost}
                    end
                    G_showSelectNumNewSDQuick(self.layerNum+1, sureToBuy,rewardTb[1],maxBuyNum,cost,0.35,costItem2,1)
                    -- local costTb = {}
                    -- costTb[cost.type.."_"..cost.key]=cost.num
                    -- if gemCost and gemCost > 0 then
                    --     costTb["gem"] = gemCost
                    -- end
                    -- smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,rewardTb[1],costTb,sureToBuy,maxBuyNum,nil,getlocal("code_gift"))
                else
                    sureToBuy(1)
                end
            end      
        else
            if costType == 0 then
                G_showTipsDialog(getlocal("backstage8410"))
            elseif costType == 1 then
                G_showTipsDialog(getlocal("fleet_go_no_time"))
            elseif costType == 2 then
                G_showTipsDialog(getlocal("fleet_go_no_time_week"))
            end
        end
    end
end

function allPropDialog:buyItemForAccessory(index)
    local item=self.curShopItem[index]
    if(item)then
        local price
        local costProp
        local maxBuyNum
        for k,v in pairs(item.price) do
            price=v
            costProp=k
        end
        local costGem=item.gems
        if(costGem>playerVoApi:getGems())then
            GemsNotEnoughDialog(nil,nil,costGem - playerVoApi:getGems(),self.layerNum+1,costGem)
            do return end
        elseif costGem > 0 then
            maxBuyNum = math.floor(playerVoApi:getGems()/costGem)
        end
        local selfProp=accessoryVoApi:getShopPropNum()
        if(selfProp[costProp]<price)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_not_enough_prop_buy",{getlocal("accessory_smelt_"..costProp)}),30)
            do return end
        elseif price > 0 then
            local canBuyNum = math.floor(selfProp[costProp]/price)
            if maxBuyNum == nil or (maxBuyNum and maxBuyNum > canBuyNum) then
                maxBuyNum = canBuyNum
            end
        end

        if maxBuyNum == nil then
            maxBuyNum = 0
        end
        
        if maxBuyNum > 0 then
            
            local function requestCallback()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),30)
                self:refreshShopInfo(self.curShopType,self.useSubTabNum)
            end
            
            local function sureToBuy(buyNum)
                local function onConfirm()
                    accessoryVoApi:buy(item.id,requestCallback,buyNum)
                end
                local costStr=getlocal("accessory_smelt_"..costProp).." x"..FormatNumber(price * buyNum)
                if(costGem>0)then
                    costStr=costStr..","..getlocal("gem").." x"..FormatNumber(costGem * buyNum)
                end
                local rewardTb=FormatItem(item.reward)
                local str=getlocal("accessory_buy_confirm",{costStr,rewardTb[1].name.." x"..FormatNumber(rewardTb[1].num * buyNum)})
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
            end
            local costTb = {}
            costTb["accessoryI_"..costProp]=price
            if costGem > 0 then
                costTb["gem"] = costGem
            end
            local rewardTb=FormatItem(item.reward)
            smallDialog:showBuyPropsDialog("TankInforPanel.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,rewardTb[1],costTb,sureToBuy,maxBuyNum,nil,getlocal("code_gift"))
        end
    end
end

------------------------军功商店 请求或刷新数据使用-------------------------------------------------
function allPropDialog:featBuyItem(index)
    local cellData=self.curShopItem[index]
    if(cellData.curTime<cellData.maxTime and rpShopVoApi:getPersonalBuy(cellData.id)<rpShopVoApi:getPersonalMaxBuy(cellData.id))then
        local function callback()
            local canBuyLb=tolua.cast(self.featBuyLbTb[cellData.id],"CCLabelTTF")
            canBuyLb:setString(getlocal("activity_vipRight_can_buy",{rpShopVoApi:getPersonalMaxBuy(cellData.id) - rpShopVoApi:getPersonalBuy(cellData.id)}))
            self:featRefresh()
        end
        rpShopVoApi:buyItem(cellData.id,callback)
    end
end
------------------------军团商店 请求或刷新数据使用-------------------------------------------------
function allPropDialog:buyItem(index,num)--只用于军团商店 第一个页签
    local cellData=self.curShopItem[index]
    if(cellData.curTime<cellData.maxTime)then
        local function callback()
            local function calSelfSubInfo(selectShop)
                if self and self.curSubTabInfo then
                    self:curSubTabInfo(selectShop,self.useSubTabNum)
                end
            end
            allShopVoApi:SocketNewData("army",self.useSubTabNum,calSelfSubInfo)
        end
        allianceShopVoApi:buyItem(self.useSubTabNum,cellData.id,nil,callback,num)
    end
end
function allPropDialog:buyItem2(index,num)--只用于军团商店 第2个页签
    local cellData=self.curShopItem[index]
    if(cellData.curTime<cellData.maxTime)then
        local function callback()
            local function calSelfSubInfo(selectShop)
                if self and self.curSubTabInfo then
                    self:curSubTabInfo(selectShop,2)
                end
            end
            allShopVoApi:SocketNewData("army",2,calSelfSubInfo,nil,true)
        end
        allianceShopVoApi:buyItem(2,cellData.id,cellData.index,callback,num)
    end
end
------------------------异元商店 请求或刷新数据使用-------------------------------------------------
function allPropDialog:diffBuyItem(shopVo)--只用于 第一个页签
    local id=shopVo.id
    local num=shopVo.num
    local shopItems=dimensionalWarVoApi:getShopItems()
    local cfg=shopItems[id]
    local rewardTb=FormatItem(cfg.reward)
    local price=cfg.price
    local maxNum=cfg.buynum

    if (num<maxNum) and (dimensionalWarVoApi:getPoint()>=price) then
        local function callback()
            self:curSubTabInfo("diff",1)
            self:tick()
            dimensionalWarVoApi:setPointDetailFlag(-1)
            local lastBuyTime=dimensionalWarVoApi:getLastBuyTime()
            self.diffIsToday=G_isToday(lastBuyTime)
        end
        dimensionalWarVoApi:buyItem(id,callback)
    end
end
------------------------军功商店 请求或刷新数据使用-------------------------------------------------
function allPropDialog:featRefresh(featItemVo)
    if(featItemVo)then
        if(featItemVo.type=="i")then
            for k,v in pairs(self.curShopItem) do
                if(v.id==featItemVo.id)then
                    v.curTime=featItemVo.buyNum
                    self.featLimitTb[v.id]:setString("("..v.curTime.."/"..v.maxTime..")")
                    if(v.curTime>=v.maxTime)then
                        local buyItem=self.featBuyItemTb[v.id]
                        local lb=tolua.cast(buyItem:getChildByTag(518),"CCLabelTTF")
                        lb:setString(getlocal("soldOut"))
                        buyItem:setEnabled(false)
                    end
                    break
                end
            end
        elseif(featItemVo.type=="a")then
            for k,v in pairs(self.curShopItem) do
                if(v.id==featItemVo.id)then
                    v.curTime=featItemVo.buyNum
                    self.featLimitTb[v.id]:setString("("..v.curTime.."/"..v.maxTime..")")
                    if(v.curTime>=v.maxTime)then
                        local buyItem=self.featBuyItemTb[v.id]
                        local lb=tolua.cast(buyItem:getChildByTag(518),"CCLabelTTF")
                        lb:setString(getlocal("soldOut"))
                        buyItem:setEnabled(false)
                    end
                    break
                end
            end
        end
    else
        local function calSelfSubInfo(selectShop,subTabNum)
            deviceHelper:luaPrint("allprop feat.....")
            if self and self.curSubTabInfo then
                self:curSubTabInfo(selectShop,subTabNum)
            end
        end
        allShopVoApi:SocketNewData("feat",self.useSubTabNum,calSelfSubInfo,true)
    end
end

-------------------------跳转按钮（金币商店 跳转背包）--------------------------------------------------------
function allPropDialog:resetGoToBtn()
    if self.curShopType == "gems" or self.curShopType == "stone" then
        local btnStr,BagItem
        if self.curShopType == "gems" then
            btnStr = getlocal("bundle")
        elseif self.curShopType == "stone" then
            btnStr = getlocal("aw_stone_sale")
        end
        if self.goToBagBtn == nil then
            local function goToBagCall(tag,object)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if self.curShopType == "gems" then--金币商店 跳转背包
                    allShopVoApi:removeSelfAllDia()
                    G_closeAllCommonDialog()
                    local td=shopVoApi:showPropDialog(3,true)
                elseif self.curShopType == "stone" then
                    local function closeCallBack()
                        local recordPoint=self.rTv:getRecordPoint()
                        self.rTv:reloadData()
                        self.rTv:recoverToRecordPoint(recordPoint)
                        self:curSubTabInfo(self.curShopType,self.useSubTabNum)
                    end
                    alienWeaponStoneVoApi:showStoneSaleSmallDialog(self.layerNum+1,closeCallBack)
                end
            end 
            
            BagItem=GetButtonItem("newUI_btn12.png","newUI_btn12.png","newUI_btn12.png",goToBagCall,11,btnStr,G_getLS(self.exchangeBtnLbSize,16),10)
            self.goToBagBtn=CCMenu:createWithItem(BagItem);
            self.goToBagBtn:setTouchPriority(-(self.layerNum-1)*20-2);
            self.rightUpBg:addChild(self.goToBagBtn)
        else
            self.goToBagBtn:setVisible(true)
            BagItem = tolua.cast(self.goToBagBtn:getChildByTag(11),"CCMenuItemSprite")
            if BagItem then
                local lb=tolua.cast(BagItem:getChildByTag(10),"CCLabelTTF")
                if lb then
                    lb:setString(btnStr)
                end
            end
        end
        self.goToBagBtn:setPosition(ccp(self.rightUpBg:getContentSize().width - BagItem:getContentSize().width * 0.5 * 0.6 - self.exchangeBtnDiffX,self.rTopIconAndLbTb[1][1]:getPositionY()))
    elseif self.goToBagBtn then
        self.goToBagBtn:setVisible(false)
    end
end
-------------------------军功商店 添加时间告示-----------------------------------------------------
function allPropDialog:addFeatBeginTime()
    local strSize2 = 20
    if G_getCurChoseLanguage() == "ru" then
        strSize2 = 15
    end
    local openLb1=GetTTFLabel(getlocal("serverwar_opentime",{""}),strSize2)
    openLb1:setColor(G_ColorGreen)
    openLb1:setAnchorPoint(ccp(0,0.5))
    openLb1:setPosition(ccp(self.rTopIconAndLbTb[1][1]:getPositionX(),self.rightUpBg:getContentSize().height*0.3))
    self.rightUpBg:addChild(openLb1)
    self.featBeginTime1 = openLb1
    local openLb2=GetTTFLabel(getlocal("rpshop_openTime"),strSize2)
    openLb2:setAnchorPoint(ccp(0,0.5))
    openLb2:setPosition(ccp(openLb1:getPositionX() + openLb1:getContentSize().width + 5,openLb1:getPositionY()))
    self.rightUpBg:addChild(openLb2)
    self.featBeginTime2 = openLb2
end
------------------------------------------------------------------------------------------------
function allPropDialog:addRefreshBtn()--某些商店的刷新使用
    if self.curShopType == "drill" or self.curShopType == "expe" or self.curShopType == "alien" then
        if self.freshBtn then
            self.freshBtn:setVisible(true)
        else
            local function touchRefreshBtn()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                -- print("~~~~~~~click refrsh in ",self.curShopType)
                if self.curShopType == "drill" then------军演商店刷新使用
                    local cost = arenaVoApi:getRefreshCost()
                    if playerVoApi:getGems()<cost then
                        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
                        return
                    end
                    local function callback()
                        local function reShop(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                                playerVoApi:setGems(playerVoApi:getGems() - cost)
                                arenaVoApi:setBuy()
                                if self and self.curSubTabInfo then
                                    self:curSubTabInfo("drill",1)
                                end
                          end
                        end
                        socketHelper:shamBattleRefshop(reShop)
                    end
                    if cost==0 then
                        callback()
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("expendition_refreshDesc",{cost}),nil,self.layerNum+1)
                    end
                elseif self.curShopType =="expe" then
                      local cost = expeditionVoApi:getRefreshCost()
                      if playerVoApi:getGems()<cost then
                          GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
                          return
                      end
                      local function callback()
                        local function reShop(fn,data)
                              local ret,sData=base:checkServerData(data)
                              if ret==true then
                                    playerVoApi:setGems(playerVoApi:getGems() - cost)
                                    expeditionVoApi:setBuy()
                                    if self and self.curSubTabInfo then
                                        self:curSubTabInfo("expe",1)
                                    end
                              end
                        end
                        socketHelper:expeditionRefshop(reShop)
                      end
                      if cost==0 then
                          callback()
                      else
                          smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("expendition_refreshDesc",{cost}),nil,self.layerNum+1)
                      end
                elseif self.curShopType == "alien" then
                    -- 当前vip等级的购买刷新次数
                    local allBuyTimes = alienShopCfg.refreshCount4Vip[playerVoApi:getVipLevel()+1]
                    -- 已经购买刷新的次数
                    local hasBuyTimes = alienTechVoApi:getShopBuyRefreshTimes()
                    if allBuyTimes-hasBuyTimes<=0 then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_refresh_end"),nil,self.layerNum+1)
                    else
                        -- 此次需要花费的钻石
                        local gemCost = alienShopCfg.refresh[hasBuyTimes + 1]
                       
                        local function refreshFunc(fn,data)
                            -- 前端扣除钻石
                            playerVoApi:setGems(playerVoApi:getGems() - gemCost)
                            -- 刷新
                            self:curSubTabInfo("alien",1)
                        end
                        
                        local function buyRefreshHandler()
                            if playerVoApi:getGems()>=gemCost then
                                alienTechVoApi:requestAlienShopData(2,refreshFunc)
                            else
                                GemsNotEnoughDialog(nil,nil,gemCost-playerVoApi:getGems(),self.layerNum+1,gemCost)
                            end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyRefreshHandler,getlocal("dialog_title_prompt"),getlocal("alien_shop_buy_refresh_prompt",{gemCost}),nil,self.layerNum+1)
                    end
                end
            end
            local refreshItem=GetButtonItem("mergedShop_btn.png","mergedShop_btn_down.png","mergedShop_btn_down.png",touchRefreshBtn,nil,getlocal("dailyTaskFlush"),G_getLS(22,18),101)
            self.freshBtn = CCMenu:createWithItem(refreshItem)
            self.freshBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            self.freshBtn:setAnchorPoint(ccp(1,0.5))
            self.rShoppingBg:addChild(self.freshBtn)
        end
        self.freshBtn:setPosition(ccp(self.rShoppingBg:getContentSize().width*0.85,self.rightDownBg:getContentSize().height * self.rightDownBg:getScaleY() *0.5))
    else
        if self.freshBtn then
            self.freshBtn:setVisible(false)
        end
    end
end

function allPropDialog:useTickDataCall(selectShop)
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if selectShop ~= "diff" then
        if self.noRecordLb then
            self.noRecordLb:removeFromParentAndCleanup(true)
            self.noRecordLb = nil
        end
    end

    if selectShop =="army" then
        if self.useSubTabNum ==nil or self.useSubTabNum == 1 then
            self.countdown=allianceShopVoApi:getNextRefreshTime(1)-base.serverTime
        elseif self.useSubTabNum == 2 and self.countdown2 == nil then
            self.countdown2=allianceShopVoApi:getNextRefreshTime(2)-base.serverTime
        elseif self.useSubTabNum == 3 and self.countdown3 == nil then
            self.countdown3=allianceShopVoApi:getNextRefreshTime(3)-base.serverTime
        end
    elseif selectShop =="diff" then
        if self.useSubTabNum == 2 then
            local pointDetail=dimensionalWarVoApi:getPointDetail()
            local num=SizeOfTable(pointDetail)
            if self.noRecordLb then
                if num == nil or num == 0 then
                    self.noRecordLb:setString(getlocal("serverwar_point_no_record"))
                    self.noRecordLb:setVisible(true)
                else
                    self.noRecordLb:setVisible(false)
                end
            else
                if num == nil or num == 0 then
                    self.noRecordLb=GetTTFLabelWrap(getlocal("serverwar_point_no_record"),30,CCSizeMake(self.rTvWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    self.noRecordLb:setPosition(getCenterPoint(self.rShoppingBg))
                    self.rShoppingBg:addChild(self.noRecordLb,1)
                    self.noRecordLb:setColor(G_ColorYellowPro)
                end
            end
            
        else
            if self.noRecordLb then
                self.noRecordLb:setVisible(false)
            end
        end
    elseif selectShop == "feat" then
        self.featLimitTb={}
        self.featBuyItemTb={}
        self.featBuyLbTb={}
    end
end
function allPropDialog:tick()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self.curShopType == "army" then
        if self.useSubTabNum == nil or self.useSubTabNum == 1 then
            if(self.countdown)then
                self.countdown=self.countdown-1
                if(self.countdown<=0)then
                    local function calSelfSubInfo(selectShop)
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo(selectShop,1)
                        end
                    end
                    allShopVoApi:SocketNewData("army",1,calSelfSubInfo,nil,true)
                end
            end
        elseif self.useSubTabNum == 2 then
            if(self.countdown2)then
                self.countdown2=self.countdown2-1
                if(self.countdown2<=0)then
                    local function calSelfSubInfo(selectShop)
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo(selectShop,2)
                        end
                    end
                    allShopVoApi:SocketNewData("army",2,calSelfSubInfo,nil,true)
                end
            end
        elseif self.useSubTabNum == 3 then
            if(self.countdown3)then
                self.countdown3=self.countdown3-1
                if(self.countdown3<=0)then
                    local function calSelfSubInfo(selectShop)
                        if self and self.curSubTabInfo then
                            self:curSubTabInfo(selectShop,3)
                        end
                    end
                    allShopVoApi:SocketNewData("army",3,calSelfSubInfo,nil,true)
                end
            end
        end
    elseif self.curShopType == "drill" then
        local isToday = arenaVoApi:isShopToday()
        if isToday==false then
            local function calSelfSubInfo(selectShop)
                if self and self.curSubTabInfo then
                    self:curSubTabInfo(selectShop,1)
                end
            end
            allShopVoApi:SocketNewData("drill",1,calSelfSubInfo,nil,true)
        end
        if self and self.rBottomDes1 then
            local time = arenaVoApi:getRefreshTime()
            local timeStr=""
            if time then
                timeStr = G_getDataTimeStr(time)
            end
            self.rBottomDes1:setString(getlocal("expeditionRefreshTime",{timeStr}))
        end
    elseif self.curShopType == "expe" then
        -- if base.ea==1 then
            local isToday = expeditionVoApi:isToday()
            if isToday==false then
                local function calSelfSubInfo(selectShop)
                    if self and self.curSubTabInfo then
                        self:curSubTabInfo(selectShop,1)
                    end
                end
                allShopVoApi:SocketNewData("expe",1,calSelfSubInfo,nil,true)
            end
        -- end
        if self and self.rBottomDes1 then
            local time = expeditionVoApi:getRefreshTime()
            local timeStr=""
            if time then
                timeStr = G_getDataTimeStr(time)
            end
            self.rBottomDes1:setString(getlocal("expeditionRefreshTime",{timeStr}))
        end
    elseif self.curShopType == "diff" then
        if self.useSubTabNum ==nil or self.useSubTabNum == 1 then
            local lb1,lb2 = allShopVoApi:getNeedrLb("diff",1)
            if lb1 and self.rTopIconAndLbTb[1] then
                self.rTopIconAndLbTb[1][2]:setString(lb1)
                self.rTopIconAndLbTb[1][3]:setPosition(ccp(self.rTopIconAndLbTb[1][2]:getPositionX() + self.rTopIconAndLbTb[1][2]:getContentSize().width + 25,self.rTopIconAndLbTb[1][2]:getPositionY()))
            end
            local lastBuyTime=dimensionalWarVoApi:getLastBuyTime()
            if lastBuyTime then
                local isBuyToday=G_isToday(lastBuyTime)
                if self.diffIsToday~=isBuyToday and isBuyToday==false then
                    dimensionalWarVoApi:resetBuyNum()
                    self.diffIsToday=isBuyToday
                    self:curSubTabInfo("diff",1)
                end
            end
        elseif self.useSubTabNum == 2 then
            local flag=dimensionalWarVoApi:getPointDetailFlag()
            if flag then
                if self.diffCallbackNum<3 and flag==-1 then
                    local function callback()
                        self:curSubTabInfo("diff",2,true)
                        dimensionalWarVoApi:setPointDetailFlag(1)
                        self.diffCallbackNum=0
                    end
                    dimensionalWarVoApi:formatPointDetail(callback)
                    self.diffCallbackNum=self.diffCallbackNum+1
                elseif flag==0 then
                    self:curSubTabInfo("diff",2)
                    dimensionalWarVoApi:setPointDetailFlag(1)
                end
            end
        end
    elseif self.curShopType == "feat" then
        if rpShopVoApi and (base.serverTime>=rpShopVoApi.dataExpireTime) and rpShopVoApi:checkShopOpen() then
            local function callback()
                self:featRefresh()
            end
            rpShopVoApi:refresh(callback)
        end
    elseif self.curShopType == "alien" then
        if self and self.rBottomDes2 then
            -- 下次刷新时间
            local time = alienTechVoApi:getAutoRefreshLeftTime()
            if time then
                local refreshTime = GetTimeStrForFleetSlot(time)
                self.rBottomDes2:setString(getlocal("expeditionRefreshTime",{refreshTime}))
            end
        end
    elseif self.curShopType == "stone" then
        local time = alienWeaponStoneVoApi:getShopInitTime()
        if time and G_isToday(time)==false then
            alienWeaponStoneVoApi:resetShopData()
            self:curSubTabInfo("stone",1)
        end
    elseif self.curShopType == "superequip" then
        if self.seLastShowTime == 0 then
            self.seLastShowTime = base.serverTime
        elseif G_isToday(self.seLastShowTime) == false then
            self.seLastShowTime = base.serverTime
            self:curSubTabInfo("superequip",1)
        end
    elseif self.curShopType=="tender" then
        local time = tenderVoApi:getInitTime()
        if time and G_isToday(time)==false then
            tenderVoApi:resetShopBuyTimes()
            self:curSubTabInfo("tender",1)
        end
    elseif self.curShopType=="armorMatrix" then
        if self.rTopIconAndLbTb[1] and self.rTopIconAndLbTb[1][2] then
            local leftTime = armorMatrixVoApi:getBuyCdTime()
            local leftTimeStr = ""
            if leftTime<0 then
                leftTimeStr = getlocal("armorMatrixShop_cd_time",{GetTimeForItemStrState(-leftTime)})
            else
                leftTimeStr = getlocal("armorMatrixShop_can_buy")
            end
            self.rTopIconAndLbTb[1][2]:setString(leftTimeStr)
        end
    elseif self.curShopType=="bestMixer" then
        if allShopVoApi:isCanGo(self.curShopType,self.useSubTabNum)==false then
            do return end
        end
        local isToday = bestMixerVoApi:checkIsToday()
        if isToday==false then
            local function calSelfSubInfo(selectShop,subTab)
                bestMixerVoApi:resetShopBuy()
                if self and self.curSubTabInfo then
                    self:curSubTabInfo(selectShop,subTab)
                end
            end
            allShopVoApi:SocketNewData("bestMixer",self.useSubTabNum,calSelfSubInfo,nil,true)
        else
            if self.rTopIconAndLbTb[1] and self.rTopIconAndLbTb[1][2] then
                self.rTopIconAndLbTb[1][2]:setString(FormatNumber(bestMixerVoApi:getMyMixCoin()))
            end
        end
    end
end

function allPropDialog:refreshArmy()
    self.countdown2 = 0--有军团内的其他成员购买了商品, 后台推来的消息
end
