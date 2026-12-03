-- 2022双11 页签2
acDouble112019Tab2New ={}
function acDouble112019Tab2New:new()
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
function acDouble112019Tab2New:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.version = acDouble112019VoApi:getVersion()
    self.switchTab,self.showIdx =acDouble112019VoApi:getSwitchTab()   --需要根据后台返回告知几个开启，具体开启是什么
    self:initAllDialog()

    local fontSize = G_getLS(24,20)

    local backSprie = G_addSp_noPlist(self.bgLayer, "public/acDouble112022/acDouble112022_tab2Banner.png", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    self.backSprie = backSprie

    local acVo = acDouble112019VoApi:getAcVo()
    local rTime = acDouble112019VoApi:getRewardTimeDuring()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt-rTime*86400)
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth*0.5+60, G_SH-157))
    self.bgLayer:addChild(messageLabel,5)

    local function touch33(...)
        local td=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_double112022_tab2_info4"),"\n",getlocal("ac_double112022_tab2_info3"),"\n",getlocal("ac_double112021_tab2_info2"),"\n",getlocal("ac_double112021_tab2_info1"),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-12)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-25, G_SH-170))
    self.bgLayer:addChild(menuDesc,5)

    local lb1 = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5-20,G_SH-210), getlocal("activity_double112022Banner_desc1"), G_getLS(36,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0),childNum=4})
    local lb2 = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth*0.5+120,G_SH-250), getlocal("activity_double112022Banner_desc2"), G_getLS(36,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(0,0,0),childNum=4})
    lb1:setRotationX(10)
    lb2:setRotationX(10)

    -- 原来版本第三个页签的内容入口
    local function enterTab2SD()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        base.setWaitTime=G_getCurDeviceMillTime()
        PlayEffect(audioCfg.mouseClick)
        local function getDataCall(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.double112019 then
                    if sData.data.double112019 then
                        acDouble112019VoApi:updateData(sData.data.double112019)
                    end
                    -- 展示弹板
                    local function refreshGiftNum()
                        local vo = acDouble112019VoApi:getAcVo()
                        local canShareNum = math.floor(vo.charge/vo.needRecharge)
                        if acDouble112019VoApi:canPlay() == false then
                            canShareNum = 0
                        end
                        if self.boxNum and tolua.cast(self.boxNum, "CCLabelTTF") then
                            self.boxNum:setString("x"..(math.max(0, canShareNum-acVo.shareNum)))
                        end

                    end
                    acDouble112019VoApi:showTab3SD(self.layerNum+1, refreshGiftNum)
                end
            end
        end
    
        socketHelper:double112019Refresh(getDataCall, 3)
    end
    local tab2Enter = G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-15,G_SH-353), getlocal("ac_double112019_btnGiftShare"), "newUI_btn4.png", "newUI_btn4.png", enterTab2SD, {touchNum=12, anchorCcp=ccp(1, 0), childNum=4})
    -- 可以分享的礼盒数量
    local canShareNum = math.floor(acVo.charge/acVo.needRecharge)
    if acDouble112019VoApi:canPlay() == false then
        canShareNum = 0
    end
    local boxIconY = G_getH(tab2Enter)+18
    local boxPic = G_addSp(tab2Enter, ccp(G_getW(tab2Enter)/2, boxIconY), "ac_double112022_giftIcon.png", {scale=0.35, anchorCcp=ccp(1, 0.5)})
    self.boxNum = G_addLb(tab2Enter, ccp(G_getW(tab2Enter)/2+5, boxIconY), "x"..(math.max(0, canShareNum-acVo.shareNum)), 20, {anchorCcp=ccp(0, 0.5)})


    if acVo and acVo.appear == 3 and acDouble112019VoApi:canPlay() == false then -- 活动领奖期的处理
        local bgH = G_SH-145
        local maskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW,bgH), {anchorCcp=ccp(0.5, 0), childNum=6, opacity=255, touchNum=13, layerNum=self.layerNum})
        G_addLb(maskBg, getCenterPoint(maskBg), getlocal("acOver"), G_getLS(30, 24), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,180,0)})
    end

    return self.bgLayer
end

function acDouble112019Tab2New:initOtherBuy(cell)
    local vo=acDouble112019VoApi:getAcVo()

    local itemData=acDouble112019VoApi:getMiaoShaItem()
    local item=FormatItem(itemData.r)[1]
    local iconSp = G_getItemIcon(item,90,true,self.layerNum+1)
    iconSp:setAnchorPoint(ccp(0.5,1))
    iconSp:setTouchPriority(-(self.layerNum-1)*20-9)
    iconSp:setPosition(ccp(115,self.tvH-42))
    cell:addChild(iconSp)

    local numLb = GetTTFLabel("x"..item.num,25)
    numLb:setAnchorPoint(ccp(1,0))
    numLb:setPosition(ccp(iconSp:getContentSize().width-10,10))
    iconSp:addChild(numLb)

    local nsize=G_getLS(20,18)

    -- 原价部分
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setAnchorPoint(ccp(0.5,0.5))
    goldIcon:setPosition(ccp(iconSp:getPositionX()-15,iconSp:getPositionY()-99))
    goldIcon:setScale(0.8)
    cell:addChild(goldIcon,1)

    local costStr = GetTTFLabel(itemData.p or "",nsize)
    costStr:setAnchorPoint(ccp(0,0.5))
    costStr:setPosition(ccp(goldIcon:getPositionX()+20,goldIcon:getPositionY()))
    cell:addChild(costStr,1)
    costStr:setColor(G_ColorOrange2)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width/rline:getContentSize().width)
    rline:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()))
    rline:setAnchorPoint(ccp(0,0.5))
    cell:addChild(rline,1)

    -- 现价部分
    local costStr2 = GetTTFLabel(itemData.g or "",nsize+2)
    costStr2:setAnchorPoint(ccp(0,0.5))
    costStr2:setPosition(ccp(costStr:getPositionX(),costStr:getPositionY()-20))
    cell:addChild(costStr2)

    local goldIconNow = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIconNow:setAnchorPoint(ccp(0.5,0.5))
    goldIconNow:setPosition(ccp(goldIcon:getPositionX(),costStr2:getPositionY()))
    cell:addChild(goldIconNow,1)

    -- 购买按钮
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
                -- subGold = subGoldTb["g0"]
            end
            if subGold and subGold >0 then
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
        -- local subGoldTb = acDouble112019VoApi:getScratchTb( )
        -- if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g0"] then
        --     subGold = subGoldTb["g0"]
        -- end
        self.td:init(panicBack,nil,false,itemData.p,itemData.g,false,subGold,sceneGame,FormatItem(itemData.r)[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
    end
    local btnPic1 = "newUI_btn5.png"
    local btnPic2 = "newUI_btn5.png"

    local buyBtn, buyMenu=G_addBtn(cell, self.layerNum, ccp(iconSp:getPositionX(),iconSp:getPositionY()-155), getlocal("ac_double112019_lab3"), btnPic1, btnPic2, touch2021, {touchNum=9, anchorCcp=ccp(0.5, 0.5)})

    -- 剩余数量
    local lastNumLb = GetTTFLabel(getlocal("activity_double112019_lastNums",{(vo.ln or 0).."/"..5}),20)
    lastNumLb:setAnchorPoint(ccp(0, 0.5))
    lastNumLb:setPosition(ccp(buyMenu:getPositionX()+G_getW(buyBtn)/2+10,buyMenu:getPositionY()))
    lastNumLb:setColor(ccc3(0, 0, 0))
    cell:addChild(lastNumLb)

    -- 刷新时间
    local lastTime_min,lastTime_sec=acDouble112019VoApi:getCountdown2()
    self.lastTimeLb = G_addWrapLb(cell, ccp(iconSp:getPositionX(),iconSp:getPositionY()+20), getlocal("ac_double112019_lab2",{lastTime_min,lastTime_sec}), G_getLS(20,16), 230,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    if vo.msflag==0 then
        buyBtn:setEnabled(true)
    else
        buyBtn:setEnabled(false)
    end

    -- 防止tableView点穿的？？？？
    local forbidLayerTV = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    forbidLayerTV:setTouchPriority(-(self.layerNum+5)*20-20)
    forbidLayerTV:setContentSize(CCSizeMake(250,225))
    forbidLayerTV:setOpacity(255)
    forbidLayerTV:setAnchorPoint(ccp(0,1))
    forbidLayerTV:setPosition(ccp(0,self.tvH))
    cell:addChild(forbidLayerTV,999)
    self.forbidLayerTV=forbidLayerTV

end

function acDouble112019Tab2New:eventHandler( handler,fn,idx,cel)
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


function acDouble112019Tab2New:initAllDialog( )
    local vo=acDouble112019VoApi:getAcVo()
    -- banner上展示的一些东西
    self.tvW=G_VisibleSizeWidth
    self.tvH=230
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,G_VisibleSizeHeight-130-self.tvH))
    self.bgLayer:addChild(self.tv,3)

    local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    maskBg2:setTouchPriority(-(self.layerNum-1)*20-11)
    maskBg2:setContentSize(CCSizeMake(self.tvW,self.tvH))
    maskBg2:setOpacity(0)
    maskBg2:setAnchorPoint(ccp(0,0))
    maskBg2:setIsSallow(true) -- 点击事件透下去
    maskBg2:setPosition(ccp(0,self.tv:getPositionY()))
    self.bgLayer:addChild(maskBg2,2)
    self.tvMask=maskBg2

    local tempIcon = G_addSp(maskBg2, ccp(115,self.tvH-42), "ac_double112021_noItem.png", {anchorCcp=ccp(0.5, 1)})
    G_addBtn(maskBg2, self.layerNum, ccp(tempIcon:getPositionX(),tempIcon:getPositionY()-155), getlocal("ac_double112019_lab3"), "newUI_btn5.png", "newUI_btn5.png", function() end, {enabled=false, anchorCcp=ccp(0.5, 0.5)})

    local maskLb = GetTTFLabel(getlocal("ac_double112019_lab16"),G_getLS(20,18))
    maskLb:setAnchorPoint(ccp(0.5,0.5))
    maskLb:setPosition(ccp(tempIcon:getPositionX(), tempIcon:getPositionY()+20))
    maskLb:setColor(G_ColorWhite)
    maskBg2:addChild(maskLb)

    -- 卖场名字
    local groupSelf = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,self.tv:getPositionY()-15), "ac_double112021_titleBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(1)
    local txtKey = "activity_double112022_tab2ShopName_"
    -- local descVer = acDouble112019VoApi:getDescVer()
    -- if vo and vo.version >= 17 and descVer then
    --     txtKey = "activity_double112024_tab2ShopNameV"..descVer.."_"
    -- end
    local titleSize = G_getLS(28,18)
    local groupStr = GetTTFLabel(getlocal(txtKey..whiShop),titleSize)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX(),groupSelf:getPositionY()-groupSelf:getContentSize().height*0.5))
    self.bgLayer:addChild(groupStr, 2)

    -- page按钮底
    G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, groupSelf:getPositionY()-G_getH(groupSelf)), "ac_double112022_btnBg.png", CCRect(15, 5, 1, 1), CCSizeMake(G_SW, 73), {anchorCcp=ccp(0.5, 1), chilNum=0})

    local function initSellDialog(i)
        if self.List[i] == nil and self.lList[i] then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112019SellDialog"
            local atDialog=acDouble112019SellDialog:new(self)
            local layer=atDialog:init(self.layerNum,i)
            layer:setPosition(0,0)
            self.lList[i]:addChild(layer,1)
            self.List[i]=atDialog
        end
    end

    for i=1,self.showIdx do
        local layer = CCLayer:create()
        layer:setPosition(0,0)
        self.bgLayer:addChild(layer,1)

        self.lList[i]=layer

        if i == 1 then
            initSellDialog(i)
        end
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=false
    local function onPage(topage)
        print("~~~~~~~~~topage: ", topage)
        initSellDialog(topage)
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
    -- if vo and vo.version >= 17 and descVer then
    --     specialTb[3][4] = descVer
    -- end
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,nil,nil,specialTb,nil,nil,1)--iconStr = "sgshop_pic_"..k       
    self.curSellTab=self.List[1]
end

function acDouble112019Tab2New:tick( )
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] and self.List[i] then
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
                    self.tvMask:setPosition(ccp(9999,self.tv:getPositionY()))
                    self.tv:setVisible(true)
                end
            else
                if self.tv:isVisible()==true then
                    self.tvMask:setVisible(true)
                    self.tvMask:setPosition(ccp(0,self.tv:getPositionY()))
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

function acDouble112019Tab2New:updateUI()
    if self.tv then
        self.tv:reloadData()
        local m,s,isIntime=acDouble112019VoApi:getCountdown2()
        if isIntime==true then
            self.tvMask:setVisible(false)
            self.tvMask:setPosition(ccp(9999,self.tv:getPositionY()))
            self.tv:setVisible(true)
            if self.forbidLayerTV then
                self.forbidLayerTV:setPosition(ccp(9999,9999))
            end
        else
            self.tvMask:setVisible(true)
            self.tvMask:setPosition(ccp(0,self.tv:getPositionY()))
            self.tv:setVisible(false)
            if self.forbidLayerTV then
                self.forbidLayerTV:setPosition(ccp(0,self.tvH))
            end
        end
    end
    if self.showIdx then
        for i=1,self.showIdx do
            if self.lList[i] and self.List[i] then
                self.List[i]:updateUI()
            end
        end
    end
end

function acDouble112019Tab2New:dispose( )
    G_rj("public/acDouble112022/acDouble112022_tab2Banner.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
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
