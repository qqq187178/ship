acDouble112019Tab2 ={}
function acDouble112019Tab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.version =1
    return nc;

end
function acDouble112019Tab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.version = acDouble112019VoApi:getVersion()
    self.switchTab,self.showIdx =acDouble112019VoApi:getSwitchTab()   --需要根据后台返回告知几个开启，具体开启是什么
    self:initAllDialog()

    local fontSize = G_getLS(24,20)

    local backSprie
    if acDouble112019VoApi:isVer2021() == true then
        backSprie = G_addSp(self.bgLayer, ccp(G_SW/2, G_VisibleSizeHeight-120), "ac_double112021_banner2.png",  {anchorCcp=ccp(0.5,1)})
    else
        backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("common_infoBg1.png",CCRect(46, 39, 1, 1),function()end)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, 80))
        backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
        self.bgLayer:addChild(backSprie)
    end
    self.backSprie = backSprie

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0.5,0))
    acLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,backSprie:getPositionY()-backSprie:getContentSize().height*0.5+5))
    self.bgLayer:addChild(acLabel,9999999)

    local acVo = acDouble112019VoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    if acVo and acVo.appear == 3 then
        local rTime = acDouble112019VoApi:getRewardTimeDuring()
        timeStr = activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-rTime*86400)
    end
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX(), acLabel:getPositionY()-10))
    self.bgLayer:addChild(messageLabel,9999999)

    local function touch33(...)
        local td=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_double112019_tab2_info5"),"\n",getlocal("ac_double112019_tab2_info4"),"\n",getlocal("ac_double112019_tab2_info3"),"\n",getlocal("ac_double112019_tab2_info2"),"\n",getlocal("ac_double112019_tab2_info1"),"\n"}
        if acDouble112019VoApi:isVer2021() == true then
            tabStr = {"\n",getlocal("ac_double112021_tab2_info6"),"\n",getlocal("ac_double112021_tab2_info5"),"\n",getlocal("ac_double112021_tab2_info4"),"\n",getlocal("ac_double112021_tab2_info3"),"\n",getlocal("ac_double112021_tab2_info2"),"\n",getlocal("ac_double112021_tab2_info1"),"\n"}
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-15)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,backSprie:getPositionY()-backSprie:getContentSize().height*0.5))
    self.bgLayer:addChild(menuDesc,999)

    if acDouble112019VoApi:isVer2021() == true then
        acLabel:setPosition(ccp(9999,9999))
        menuDesc:setPosition(ccp(G_VisibleSizeWidth-25,G_SH-180))
        messageLabel:setPosition(ccp(G_VisibleSizeWidth*0.5+60,G_SH-150))
        G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5-20,G_SH-210), getlocal("ac_d11_banner_desc1"), G_getLS(36,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254,246,206),childNum=9999})
        -- G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,G_SH-220), "ac_double112021_textX.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5+120,G_SH-250), getlocal("ac_d11_banner_desc2"), G_getLS(36,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254,246,206),childNum=9999})

        local function openDialog()
            local function cb()
                self:updateUI()
            end
            local td = acDouble112021BoxSDialog:new(cb)
            local params = {layerNum = self.layerNum+10, titleStr = getlocal("ac_double112021_sd_title"), width = 620, height = 750}
            td:init(params)
        end
        local numbg = G_addSp(backSprie, ccp(G_SW-100,30), "ac_double112021_Tab1_numBg.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum+1,callFun=openDialog})
        G_addBtn(numbg, self.layerNum+1, ccp(G_getW(numbg),G_getH(numbg)/2), nil, "ac_double112021_Tab1_plus.png", "ac_double112021_Tab1_plus.png", openDialog, {anchorCcp=ccp(0,0.5)})
        local tempItem = {double112019={{p0=1,index=1},{p1=1,index=2},{p2=1,index=3},{p3=1,index=4},{p4=1,index=5},{p5=1,index=6},{p6=1,index=7},{p7=1,index=8},{p8=1,index=9},{p9=1,index=10},{p10=1,index=11}}}
        local showItem = FormatItem(tempItem,nil,true)[1]
        showItem.num = acDouble112019VoApi:getG0Num()
        G_addItem(numbg, self.layerNum+1, ccp(15,G_getH(numbg)/2), 80, showItem, {isNoBg=true,anchorCcp=ccp(1,0.5)})
        -- G_addSp(numbg, ccp(12,G_getH(numbg)/2), "ac_double112021_p0.png", {anchorCcp=ccp(1,0.5),scale=0.4})
        self.g0Lb = G_addLb(numbg, getCenterPoint(numbg), FormatNumber(acDouble112019VoApi:getG0Num()), 18, {anchorCcp=ccp(0.5,0.5)})
    end

    if acVo and acVo.appear == 3 and acDouble112019VoApi:canPlay() == false then -- 活动领奖期的处理
        local bgH = G_SH-145
        local maskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,bgH), {anchorCcp=ccp(0.5, 0), childNum=100, opacity=255, touchNum=11, layerNum=self.layerNum})
        G_addLb(maskBg, getCenterPoint(maskBg), getlocal("acOver"), G_getLS(30, 24), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,180,0)})
    end

    return self.bgLayer
end

function acDouble112019Tab2:initOtherBuy(cell)
    local vo=acDouble112019VoApi:getAcVo()

    local bkg
    if acDouble112019VoApi:isVer2021() == true then
        bkg = G_addSp(cell, ccp(self.tvW*0.5,20), "ac_double112021_banner2.png",  {anchorCcp=ccp(0.5,0),childNum=0,opacity=0})
        
    else
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        bkg =CCSprite:create("public/ac_double112019_Bg.jpg") --ac_double112021_banner1.jpg
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        bkg:setAnchorPoint(ccp(0.5,0))
        bkg:setPosition(ccp(self.tvW*0.5,0))
        cell:addChild(bkg)
    end
    


    local itemData=acDouble112019VoApi:getMiaoShaItem()
    local item=FormatItem(itemData.r)[1]
    local iconSp = G_getItemIcon(item,90,true,self.layerNum+1)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setTouchPriority(-(self.layerNum-1)*20-9)
    iconSp:setPosition(ccp(20,self.tvH-20))
    cell:addChild(iconSp)

    local numLb = GetTTFLabel("x"..item.num,25)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(ccp(iconSp:getContentSize().width-10,10))
    iconSp:addChild(numLb)

    local nsize=G_getLS(20,18)
    local nameLb = GetTTFLabelWrap(item.name,nsize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(ccp(iconSp:getPositionX()+iconSp:getContentSize().width+5, iconSp:getPositionY()))
    cell:addChild(nameLb)
    
    local lastNumLb = GetTTFLabel(getlocal("activity_double112019_lastNums",{vo.ln or 0}),20)
    lastNumLb:setAnchorPoint(ccp(0,0))
    lastNumLb:setPosition(ccp(iconSp:getPositionX()+10,iconSp:getPositionY()-iconSp:getContentSize().height-20))
    cell:addChild(lastNumLb)

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setAnchorPoint(ccp(0,1))
    goldIcon:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-15))
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(itemData.p or "",nsize)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(ccp(goldIcon:getPositionX()+35,goldIcon:getPositionY()))
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorOrange2)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    rline:setAnchorPoint(ccp(0,0.5))
    cell:addChild(rline,1)

    local costStr2 = GetTTFLabel(itemData.g or "",nsize+2)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()-25))
    cell:addChild(costStr2)

    local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
            PlayEffect(audioCfg.mouseClick)
            local needGemsNum = acDouble112019VoApi:getMiaoShaItem().g
            local subGold =nil
            local subGoldTb = acDouble112019VoApi:getScratchTb( )
            if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g0"] then
                subGold = subGoldTb["g0"]
            end
            if subGold and subGold >0 and acDouble112019VoApi:isVer2021() == true then
                if needGemsNum-subGold >= math.floor(needGemsNum*vo.rate) then
                    needGemsNum =needGemsNum-subGold
                else
                    needGemsNum =needGemsNum -math.floor(needGemsNum*vo.rate)
                end
            end
            if needGemsNum>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
            else
                local function buyHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.double112019 then
                        acDouble112019VoApi:updateData(sData.data.double112019)
                        playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)
                        self:updateUI()
                        if sData.data.reward then
                            FormatItem2(sData.data.reward,true,true)
                        end
                    end
                end
                socketHelper:double112019PanicBuying(buyHandler,"buyquick",nil,nil,nil,nil,vo.msItemId)
            end
        end
    end
    local function touch2021()
        local function panicBack( ... )
            touch()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SellShowSureDialog"
        self.td=acDouble112019SellShowSureDialog:new()
        local subGold =nil
        local subGoldTb = acDouble112019VoApi:getScratchTb( )
        if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g0"] then
            subGold = subGoldTb["g0"]
        end
        self.td:init(panicBack,nil,false,itemData.p,itemData.g,true,subGold,sceneGame,FormatItem(itemData.r)[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
    end
    local callFun = touch
    local btnPic1 = "common_sy2_btn.png"
    local btnPic2 = "common_sy2_btnDown.png"
    if acDouble112019VoApi:isVer2021() == true then
        callFun = touch2021
        btnPic1 = "newUI_btn2.png"
        btnPic2 = "newUI_btn2.png"
    end

    local buyBtn=GetButtonItem(btnPic1,btnPic2,btnPic2,callFun,nil,getlocal("ac_double112019_lab3"),nsize)
    buyBtn:setAnchorPoint(ccp(1,1))
    local buyMenu=CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    buyMenu:setPosition(ccp(self.tvW-15,iconSp:getPositionY()-20))
    cell:addChild(buyMenu)

    local lastTime_min,lastTime_sec=acDouble112019VoApi:getCountdown2()
    self.lastTimeLb = GetTTFLabelWrap(getlocal("ac_double112019_lab2",{lastTime_min,lastTime_sec}),G_getLS(20,16),CCSizeMake(230,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
    self.lastTimeLb:setAnchorPoint(ccp(1,1))
    self.lastTimeLb:setPosition(ccp(self.tvW-10,iconSp:getPositionY()-90))
    self.lastTimeLb:setColor(G_ColorBlue)
    cell:addChild(self.lastTimeLb)

    if vo.msflag==0 then
        buyBtn:setEnabled(true)
    else
        buyBtn:setEnabled(false)
    end
    if acDouble112019VoApi:isVer2021() == true then
        iconSp:setPosition(ccp(45,self.tvH-37))
        self.lastTimeLb:setAnchorPoint(ccp(0.5,0))
        self.lastTimeLb:setPosition(ccp(90,iconSp:getPositionY()+2))
        buyMenu:setPosition(ccp(170,iconSp:getPositionY()-135))
        lastNumLb:setPosition(ccp(80,iconSp:getPositionY()-110))
        lastNumLb:setString((vo.ln or 0).."/"..5)
        nameLb:setPosition(ccp(9999,9999))
        goldIcon:setPosition(ccp(50,iconSp:getPositionY()-105))
        costStr:setPosition(ccp(9999,9999))
        rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
        costStr2:setPosition(ccp(goldIcon:getPositionX()+35,goldIcon:getPositionY()-15))

        local forbidLayerTV = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
        forbidLayerTV:setTouchPriority(-(self.layerNum+5)*20-20)
        forbidLayerTV:setContentSize(CCSizeMake(250,300))
        forbidLayerTV:setOpacity(255)
        forbidLayerTV:setAnchorPoint(ccp(0,1))
        forbidLayerTV:setPosition(ccp(0,self.tvH))
        cell:addChild(forbidLayerTV,999)
        self.forbidLayerTV=forbidLayerTV
    end
end

function acDouble112019Tab2:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvW, self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        self:initOtherBuy(cell)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function acDouble112019Tab2:initAllDialog( )
    local vo=acDouble112019VoApi:getAcVo()
    self.tvW=G_VisibleSizeWidth-40
    self.tvH=144
    if acDouble112019VoApi:isVer2021() == true then
        self.tvH=250
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(20,G_VisibleSizeHeight-240-self.tvH))
    if acDouble112019VoApi:isVer2021() == true then
        self.tv:setPosition(ccp(20,G_VisibleSizeHeight-134-self.tvH-40))
    end
    if acDouble112019VoApi:isVer2021() == true then
        self.bgLayer:addChild(self.tv,999)
    else
        self.bgLayer:addChild(self.tv)
    end

    local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    maskBg2:setTouchPriority(-(self.layerNum-1)*20-20)
    maskBg2:setContentSize(CCSizeMake(self.tvW,self.tvH))
    maskBg2:setOpacity(250)
    maskBg2:setAnchorPoint(ccp(0,0))
    maskBg2:setIsSallow(true) -- 点击事件透下去
    maskBg2:setPosition(ccp(20,self.tv:getPositionY()))
    self.bgLayer:addChild(maskBg2,2)
    self.tvMask=maskBg2

    local lbsize = 26
    if acDouble112019VoApi:isVer2021() == true then
        lbsize = G_getLS(26,16)
    end
    local maskLb = GetTTFLabel(getlocal("ac_double112019_lab16"),lbsize)
    maskLb:setAnchorPoint(ccp(0.5,0.5))
    maskLb:setPosition(ccp(maskBg2:getContentSize().width*0.5,maskBg2:getContentSize().height*0.5))
    maskLb:setColor(G_ColorRed)
    maskBg2:addChild(maskLb)
    if acDouble112019VoApi:isVer2021() == true then
        maskBg2:setOpacity(0)
        maskLb:setPosition(ccp(maskBg2:getContentSize().width*0.5-200,maskBg2:getContentSize().height*0.5+175))
        maskLb:setColor(G_ColorWhite)
        G_addSp(maskBg2, ccp(55,190), "ac_double112021_noItem.png", ptb)
        G_addBtn(maskBg2, self.layerNum, ccp(15,120), getlocal("ac_double112019_lab3"), "newUI_btn1.png", "newUI_btn1.png", function() end, {enabled=false})
    end
    

    local function nilFun(hd,fn,idx)
    end
    local bigBg =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),nilFun)
    bigBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, self.tv:getPositionY()-30))
    bigBg:setAnchorPoint(ccp(0,0))
    bigBg:setPosition(ccp(20,30))
    self.bgLayer:addChild(bigBg)
    if acDouble112019VoApi:isVer2021() == true then
        bigBg:setOpacity(0)
    end

    local picName = "common_bgTitle.png"
    if acDouble112019VoApi:isVer2021() == true then
        self.tvMask:setOpacity(0)
        picName = "ac_double112021_titleBg.png"
    end
    local groupSelf = CCSprite:createWithSpriteFrameName(picName)
    groupSelf:setAnchorPoint(ccp(0.5,1))
    groupSelf:setScaleX((G_VisibleSizeWidth-40)/groupSelf:getContentSize().width)
    groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5,self.tv:getPositionY()))
    self.bgLayer:addChild(groupSelf)
    if acDouble112019VoApi:isVer2021() == true then
        groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5,self.tv:getPositionY()+12))
    end

    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(1)
    -- local txtKey = "activity_double112019_shopName_"
    -- local titleSize = G_getLS(28,18)
    -- if vo.version >= 4 then
    --     txtKey = "activity_double112019_shopName_new_"
    --     if vo.version == 12 or vo.version == 13 then
    --         txtKey = "activity_double112019_shopName2023_"
    --     end
    -- end
    -- if acDouble112019VoApi:isVer2021() == true then
    --     txtKey = "activity_double112021_tab2ShopName_"
    -- end

    local txtKey = "activity_double112019_shopName_"
    local titleSize = G_getLS(28,18)
    if acDouble112019VoApi:getDescVer() == 1 then
        txtKey = "activity_double112022_tab2ShopName_"
    elseif acDouble112019VoApi:getDescVer() == 5 then
    elseif acDouble112019VoApi:getDescVer() == 6 then
        txtKey = "activity_double112019_shopName_6_"
    end

    local groupStr = GetTTFLabel(getlocal(txtKey..whiShop),titleSize)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX(),groupSelf:getPositionY()-groupSelf:getContentSize().height*0.5))
    self.bgLayer:addChild(groupStr)
    groupStr:setColor(G_ColorBlue)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SellDialog"
    for i=1,self.showIdx do
        local atDialog=acDouble112019SellDialog:new(self)
        local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.lList[i]=layer
        self.List[i]=atDialog
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=false
    local function onPage(topage)
        -- print("~~~~~~~~~topage: ", topage)
        local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(topage)
        groupStr:setString(getlocal(txtKey..whiShop))
        self.curSellTab=self.List[topage]
    end
    local posY = G_VisibleSizeHeight*0.4
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-40,posY)
    local specialTb = {}
    specialTb[1] =true
    specialTb[2] =2
    specialTb[3] ={}
    specialTb[3][1] ="double112019"
    specialTb[3][2] =self.showIdx
    if vo.version >= 4 then
        specialTb[3][3] = vo.version
    end
    if vo.appear then
        specialTb[3][4] = vo.appear
    end
    specialTb[3][5] = acDouble112019VoApi:getDescVer()
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb)--iconStr = "sgshop_pic_"..k
    self.curSellTab=self.List[1]

    local maskSpHeight=self.bgLayer:getContentSize().height-133
    for k=1,3 do
        local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        leftMaskSp:setAnchorPoint(ccp(0,0))
        leftMaskSp:setPosition(0,38)
        leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
        self.bgLayer:addChild(leftMaskSp,6)

        local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
        rightMaskSp:setFlipX(true)
        rightMaskSp:setAnchorPoint(ccp(0,0))
        rightMaskSp:setPosition(self.bgLayer:getContentSize().width-rightMaskSp:getContentSize().width,38)
        rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
        self.bgLayer:addChild(rightMaskSp,6)
    end
end

function acDouble112019Tab2:tick( )
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] then
                self.List[i]:tick()
            end
        end
    end

    local vo=acDouble112019VoApi:getAcVo()
    if self.g0Lb then
        self.g0Lb:setString(FormatNumber(acDouble112019VoApi:getG0Num()))
    end
    if self.lastTimeLb then
        local min,sec,isIntime=acDouble112019VoApi:getCountdown2()
        self.lastTimeLb:setString(getlocal("ac_double112019_lab2",{min,sec}))

        if self.tv and self.tvMask then
            if isIntime==true then
                if self.tv:isVisible()==false then
                    self.tvMask:setVisible(false)
                    self.tvMask:setPosition(ccp(9999,G_VisibleSizeHeight-220-self.tvH))
                    self.tv:setVisible(true)
                end
            else
                if self.tv:isVisible()==true then
                    self.tvMask:setVisible(true)
                    self.tvMask:setPosition(ccp(40,G_VisibleSizeHeight-220-self.tvH))
                    self.tv:setVisible(false)
                end
            end
        end

        if tostring(min)=="59" and (tostring(sec)=="59" or tostring(sec)=="58") then
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.double112019 then
                        if sData.data.double112019 then
                            acDouble112019VoApi:updateData(sData.data.double112019)
                        end
                        self:updateUI()
                    end
                end
            end
            socketHelper:double112019Refresh(getRawardCallback,2)
        end
    end
end

function acDouble112019Tab2:updateUI()
    if self.tv then
        self.tv:reloadData()
        local m,s,isIntime=acDouble112019VoApi:getCountdown2()
        if isIntime==true then
            self.tvMask:setVisible(false)
            self.tvMask:setPosition(ccp(9999,G_VisibleSizeHeight-240-self.tvH))
            self.tv:setVisible(true)
            if self.forbidLayerTV then
                self.forbidLayerTV:setPosition(ccp(9999,9999))
            end
        else
            self.tvMask:setVisible(true)
            self.tvMask:setPosition(ccp(20,G_VisibleSizeHeight-240-self.tvH))
            self.tv:setVisible(false)
            if self.forbidLayerTV then
                self.forbidLayerTV:setPosition(ccp(0,self.tvH))
            end
        end
    end
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] then
                self.List[i]:updateUI()
            end
        end
    end
end

function acDouble112019Tab2:dispose( )
    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.showIdx =nil
    self.lList={}
    self.List={}
    self.switchTab={}
    self.upLayer=nil
    self.curSellTab={}
    self.version =nil
end
