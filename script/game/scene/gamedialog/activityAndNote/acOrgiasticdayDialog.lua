acOrgiasticdayDialog=commonDialog:new()

function acOrgiasticdayDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv =nil
    self.curState=0

    spriteController:addPlist("public/acOrgiasticday1.plist")
    spriteController:addTexture("public/acOrgiasticday1.png")

    require "luascript/script/game/scene/gamedialog/activityAndNote/sellShowSureDialog"
    return nc;

end

function acOrgiasticdayDialog:initTableView( )
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function callFun(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            acOrgiasticdayVoApi:updata(sData.data)
            self:initUpPanel()
            self:tick()
        end
    end
    socketHelper:orgiasticday_shoplist(callFun)
end

function acOrgiasticdayDialog:initUpPanel()
    if self.bgLayer ==nil then
        do return end
    end
    local vo=acOrgiasticdayVoApi:getAcVo()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local midautumnBg=CCSprite:create("public/acOrgiasticdayBkg.jpg")
    midautumnBg:setAnchorPoint(ccp(0.5,1))
    midautumnBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80))
    self.bgLayer:addChild(midautumnBg)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 动画
    self:addTopEff(midautumnBg, ccp(G_getW(midautumnBg)/2, G_getH(midautumnBg)), ccp(0.5, 1))

    local fontSize = 25
    if G_isLongLanguage() then
        fontSize = 18
    end

    -- "疯狂秒杀"
    local tlb = GetTTFLabel(getlocal("ac_orgiasticday_lab4"),fontSize+2)
    tlb:setAnchorPoint(ccp(0.5, 1))
    tlb:setPosition(ccp(G_SW*0.5, G_SH-90))
    tlb:setColor(ccc3(241, 216, 180))
    self.bgLayer:addChild(tlb)

    -- 活动时间
    local acVo = acOrgiasticdayVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)

    local lbNode = CCNode:create()
    lbNode:setAnchorPoint(ccp(0.5, 0.5))
    lbNode:setPosition(G_SW*0.5, tlb:getPositionY() - G_getH(tlb) - 20)
    self.bgLayer:addChild(lbNode)

    local acLabel = G_addLb(lbNode, ccp(0, 0), getlocal("activity_timeLabel"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), fColor=G_subTitleColor})
    local messageLabel = G_addLb(lbNode, ccp(G_getW(acLabel) + 5, 0), timeStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    local lbWidth = G_getW(acLabel) + 5 + G_getW(messageLabel)
    lbNode:setContentSize(CCSizeMake(lbWidth,1))

    -- 刷洗倒计时
    self.tlb1 = GetTTFLabel("",25)
    self.tlb1:setAnchorPoint(ccp(0.5,1))
    self.tlb1:setPosition(ccp(G_VisibleSizeWidth*0.5, G_SH - 420))
    self.bgLayer:addChild(self.tlb1)

    -- 遮罩的板子
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("acOrgiasticday_mask.png",CCRect(2,2,2,2),function()end)
    maskSp:setAnchorPoint(ccp(0.5,0))
    maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
    maskSp:setPosition(ccp(G_VisibleSizeWidth*0.5,self.tlb1:getPositionY()))
    self.bgLayer:addChild(maskSp,10)
    maskSp:setVisible(false)
    maskSp:setIsSallow(false)
    self.maskSp=maskSp

    -- 开启倒计时
    self.tlb2 = GetTTFLabel("",fontSize+5)
    self.tlb2:setAnchorPoint(ccp(0.5,0.5))
    self.tlb2:setPosition(ccp(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5))
    maskSp:addChild(self.tlb2)

    -- i
    local function touch33(...)
        local td=smallDialog:new()
        local tabStr = nil 
        local stT=vo.timeShow[1]
        local etT=vo.timeShow[2]
        tabStr ={"\n",getlocal("ac_orgiasticday_tab1_info4"),"\n",getlocal("ac_orgiasticday_tab1_info3"),"\n",getlocal("ac_orgiasticday_tab1_info2"),"\n",getlocal("ac_orgiasticday_tab1_info1",{stT,etT}),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 80, tlb:getPositionY() - G_getH(tlb) - 20))
    self.bgLayer:addChild(menuDesc,55)

    -- tv2
    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth-50,250),nil)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(25,maskSp:getPositionY()))
    self.tv2:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv2, 5)

    -- 标题背景及文字
    local groupSelf = CCSprite:createWithSpriteFrameName("acOrgiasticday_devideLine.png")
    groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5,midautumnBg:getPositionY() - G_getH(midautumnBg) - 15))
    groupSelf:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(groupSelf)

    local gtLb = GetTTFLabel(getlocal("ac_orgiasticday_lab5"),fontSize)
    gtLb:setAnchorPoint(ccp(0.5,0.5))
    gtLb:setPosition(ccp(groupSelf:getContentSize().width*0.5,groupSelf:getContentSize().height*0.5))
    gtLb:setColor(G_ColorYellow)
    groupSelf:addChild(gtLb)

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)

    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, groupSelf:getPositionY() - G_getH(groupSelf) - 15 - 20),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 5)
end

-- banner上的动画
function acOrgiasticdayDialog:addTopEff(parent, pos, anchor)
    local effSp=G_addSp(parent, pos, "acOrgiasticday_topCircle.png", {anchorCcp=anchor, childNum=2})
    local fadeOut=CCFadeOut:create(1)
    local fadeIn=CCFadeIn:create(1)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    local repeatForever=CCRepeatForever:create(seq)
    effSp:runAction(repeatForever)
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    local effSp2 = G_addOneEff(parent, ccp(0, G_getH(parent)), 8, "acOrgiasticday_bannerEff_",{delay=0.125, isblend=false, anchorCcp=ccp(0, 1)})
    G_setBlendFunc(effSp2, GL_SRC_ALPHA, GL_ONE)

    local effSp3 = G_addOneEff(parent, ccp(G_getW(parent) - 160, G_getH(parent)), 8, "acOrgiasticday_bannerEff_",{delay=0.125, isblend=false, anchorCcp=ccp(1, 1)})
    effSp3:setRotationY(180)
    G_setBlendFunc(effSp2, GL_SRC_ALPHA, GL_ONE)
end

function acOrgiasticdayDialog:eventHandler( handler,fn,idx,cel)
    local vo=acOrgiasticdayVoApi:getAcVo()
    local resNums = SizeOfTable(vo.buyShop)
    local hangNum = math.ceil(resNums/4)
    local cellH = 210*hangNum+20
if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_VisibleSizeWidth, cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    self:pushRes(cell,vo.buyShop,cellH,false)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acOrgiasticdayDialog:eventHandler2( handler,fn,idx,cel)
    local vo=acOrgiasticdayVoApi:getAcVo()
if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return CCSizeMake(G_VisibleSizeWidth-50, 250)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    self:pushRes(cell,vo.grabShop,250,true)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acOrgiasticdayDialog:pushRes(inBglayer,list,cellH,isGrabShop)
    local strSize2 = 16
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =24
    elseif G_getCurChoseLanguage() =="ru" then
        strSize2 =13
    end

    local vo=acOrgiasticdayVoApi:getAcVo()
    local picStr = "Icon_BG.png"
    local picNums = 10
    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"
    local resNums = SizeOfTable(list)
    local hangNum = math.ceil(resNums/3)
    local picShowPos = G_VisibleSizeWidth-40
    if isGrabShop then
        picShowPos = G_VisibleSizeWidth-80
    end
    local m = 0
    local n = 10
    for i=1,hangNum do
        for j=1,4 do
            m=m+1
            n =n+1
            if  m <= resNums then
                local itemH=210
                local needWidth = 79+5*j+picShowPos*0.25*(j-1)
                
                if isGrabShop then
                    itemH=250
                    needWidth = 55+picShowPos*0.09*j+picShowPos*0.25*(j-1)
                end
                local strHeightPos=nil
                local info=list[(i-1)*4+j]
                local costNum = info.p
                local halfNum = info.g
                local lastNum = info.bn
                local rewardData = FormatItem(info.r)[1]
                if rewardData and SizeOfTable(rewardData)>0 then
                    picStr =rewardData.pic
                    picNums =rewardData.num
                end

                local function touch(tag,object)
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
                    end
                    PlayEffect(audioCfg.mouseClick)
                    
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        local itemInfo=list[tag]
                        if itemInfo.left<1 or (itemInfo.isBuy and itemInfo.isBuy==1) then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_double11_buyEndNums",{getlocal("activity_double11_buyEndNums")}),30)
                            do return end
                        end
                        self:buyHandler(tag,list,isGrabShop)
                    end
                end

                local bstr="acOrgiasticday_5.png"
                if isGrabShop then
                    bstr="acOrgiasticday_4.png"

                    local iconBkg = CCSprite:createWithSpriteFrameName("acOrgiasticday_2.png")
                    iconBkg:setAnchorPoint(ccp(0.5,0.5))
                    iconBkg:setPosition(ccp(needWidth,cellH-itemH*(i-0.5)+28))
                    inBglayer:addChild(iconBkg)
                end

                local sellBtn=GetButtonItem(bstr,bstr,bstr,touch,(i-1)*4+j)--------------假数据 用配置里的数据 
                local sellMenu=CCMenu:createWithItem(sellBtn)
                sellMenu:setAnchorPoint(ccp(0.5,0))
                sellMenu:setPosition(ccp(needWidth,cellH-itemH*(i-0.5)-10))
                sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                inBglayer:addChild(sellMenu,1)

                -- 框外边转圈的动画
                if isGrabShop then
                    local effSp = G_addOneEff(inBglayer, ccp(needWidth, cellH-itemH*(i-0.5)-40), 8, "acOrgiasticday_topCellEff_",{delay=0.125,isblend=false})
                    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
                    effSp:setScale(2)
                end

                local pic, picScale = G_getItemIcon(rewardData,100,false)
                pic:setAnchorPoint(ccp(0.5,0.5))
                pic:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()+32))
                inBglayer:addChild(pic,1)
                pic:setScale(85/pic:getContentSize().width)
                strHeightPos = sellMenu:getPositionY()-25 --pic:getPositionY()-pic:getContentSize().height*0.5-5
                
                local picNumsStr = GetTTFLabel("x"..picNums,22)
                picNumsStr:setAnchorPoint(ccp(1,0))
                picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(picNumsStr,2)

                -- 数量下面的黑背景
                local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
                strBg:setAnchorPoint(ccp(1,0))
                strBg:setOpacity(150)
                strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
                strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
                strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(strBg,1)

                if isGrabShop and (info.isBuy and info.isBuy==1) then
                    local retimeBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
                    retimeBg:setContentSize(CCSizeMake(sellBtn:getContentSize().width,sellBtn:getContentSize().height))
                    retimeBg:setAnchorPoint(ccp(0.5,0.5))
                    retimeBg:setTouchPriority(-(self.layerNum-1)*20-5)
                    retimeBg:setOpacity(200)
                    retimeBg:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
                    inBglayer:addChild(retimeBg,2)

                    local panicedOver=GetTTFLabelWrap(getlocal("hasBuy"),strSize2,CCSizeMake(80,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    panicedOver:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()))
                    panicedOver:setAnchorPoint(ccp(0.5,0.5));
                    inBglayer:addChild(panicedOver,2)
                    panicedOver:setColor(G_ColorRed)
                end

                -- 剩余多少组
                local hasNum = info.left
                local lastStr=getlocal("activity_double11_lastNums",{hasNum})
                if G_isLongLanguage() then
                    lastStr="x "..hasNum
                end
                local lastNumsStr = GetTTFLabel(lastStr,strSize2-2)
                lastNumsStr:setAnchorPoint(ccp(0.5, 1))
                lastNumsStr:setPosition(ccp(pic:getPositionX(),pic:getPositionY() - (G_getH(pic)/2 * picScale) - 5))
                inBglayer:addChild(lastNumsStr,1)

                -- 钻石图标
                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setScale(0.8)
                goldIcon:setAnchorPoint(ccp(0,1))
                goldIcon:setPosition(ccp(pic:getPositionX()-50,strHeightPos - 40))
                inBglayer:addChild(goldIcon,1)
                
                -- 原价
                local costStr = GetTTFLabel(costNum,22)
                costStr:setAnchorPoint(ccp(0,0.5))
                costStr:setPosition(ccp(goldIcon:getPositionX()+35,strHeightPos - 38))
                inBglayer:addChild(costStr,1)
                costStr:setColor(G_ColorRed)

                -- 红色线
                local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                rline:setAnchorPoint(ccp(0,0.5))
                rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                rline:setPosition(ccp(costStr:getPositionX(),strHeightPos - 40))
                inBglayer:addChild(rline,1)

                -- 折扣价
                local costStr2 = GetTTFLabel(halfNum,22)
                costStr2:setAnchorPoint(ccp(0,0.5))
                costStr2:setColor(G_ColorYellow)
                costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-60))
                inBglayer:addChild(costStr2,1)


                -- 折扣值
                local saleNum = string.format("%.2f",(costNum-halfNum)/costNum)*100
                local sellIcon = CCSprite:createWithSpriteFrameName("acOrgiasticday_discountBg.png")
                sellIcon:setPosition(ccp(sellMenu:getPositionX()+50,sellMenu:getPositionY()+82))
                sellIcon:ignoreAnchorPointForPosition(false)
                sellIcon:setAnchorPoint(ccp(0.5,0.5))
                sellIcon:setScale(0.8)
                inBglayer:addChild(sellIcon,2)

                local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                saleNumStr:setPosition(getCenterPoint(sellIcon))
                sellIcon:addChild(saleNumStr)
            end
        end
    end
end

function acOrgiasticdayDialog:buyHandler(tag,list,isGrabShop)
    local vo=acOrgiasticdayVoApi:getAcVo()
    local itemInfo=list[tag]
    local rd = FormatItem(itemInfo.r)[1]
    rd.pic=G_getItemIcon(rd,100,false)
    local cNum=itemInfo.p
    local hNum=itemInfo.g
    local lNum=itemInfo.left
    local function panicBack()
        if playerVo.gems<hNum then
            local function jumpGemDlg()
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{hNum,playerVo.gems,hNum-playerVo.gems}),nil,self.layerNum+1)
            do return end
        end

        local function callFun(fnx,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local function callFun2(fn2,data2)
                    local ret2,sData2 = base:checkServerData(data2)
                    if ret2==true then
                        acOrgiasticdayVoApi:updata(sData2.data)
                        self:refresh()
                    end
                end
                socketHelper:orgiasticday_shoplist(callFun2)

                if sData.data and sData.data.reward then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-hNum)

                    local reward = FormatItem(sData.data.reward)
                    G_showRewardTip(reward)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num,true,true,true)
                    end
                end
            end
        end
        if isGrabShop==true then
            socketHelper:orgiasticday_grab(itemInfo.id,callFun)
        else
            socketHelper:orgiasticday_buy(itemInfo.id,callFun)
        end
    end 

    self.td=sellShowSureDialog:new()
    self.td:init(panicBack,nil,false,cNum,hNum,false,nil,sceneGame,rd,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
end

function acOrgiasticdayDialog:refresh()
    if self.bgLayer then
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        if self.tv2 then
            local recordPoint = self.tv2:getRecordPoint()
            self.tv2:reloadData()
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    end
end

function acOrgiasticdayDialog:tick( )
    local vo=acOrgiasticdayVoApi:getAcVo()
    local state=acOrgiasticdayVoApi:getSellState()
    local hour,min,sec =acOrgiasticdayVoApi:getCountdown()
    local stT=vo.timeShow[1]
    local etT=vo.timeShow[2]
    if self.tlb1 then
        if state==1 then
            self.tlb1:setVisible(false)
            self.tv2:setVisible(false)
            self.maskSp:setVisible(true)
            self.maskSp:setIsSallow(true)
            self.tlb2:setString(getlocal("ac_orgiasticday_lab1",{stT-hour-1,min,sec}))
        elseif state==2 then
            self.tlb1:setVisible(true)
            self.tv2:setVisible(true)
            self.maskSp:setVisible(false)
            self.maskSp:setIsSallow(false)
            local shoH=(hour-stT)%2
            if shoH==0 then
                shoH=2
            end
            self.tlb1:setString(getlocal("ac_orgiasticday_lab2",{shoH-1,min,sec}))
        elseif state==3 then
            self.tlb1:setVisible(false)
            self.tv2:setVisible(false)
            self.maskSp:setVisible(true)
            self.maskSp:setIsSallow(true)
            self.tlb2:setString(getlocal("ac_orgiasticday_lab3"))
        end
    end
    if self.curState~=state or (min==59 and sec>55) then
        self.curState=state
        local function callFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                acOrgiasticdayVoApi:updata(sData.data)
                self:refresh()
            end
        end
        socketHelper:orgiasticday_shoplist(callFun)
    end
end
function acOrgiasticdayDialog:dispose()
    spriteController:removePlist("public/acOrgiasticday1.plist")
    spriteController:removeTexture("public/acOrgiasticday1.png")

    self.layerNum=nil
    self.bgLayer=nil
    self.tv =nil
end
