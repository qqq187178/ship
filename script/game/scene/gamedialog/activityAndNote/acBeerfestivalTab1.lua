acBeerfestivalTab1=commonDialog:new()

function acBeerfestivalTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acBeerfestivalTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.appear = acBeerfestivalVoApi:getAppear()

    self:initView()
    return self.bgLayer
end

function acBeerfestivalTab1:initView()
    self.posY=G_VisibleSizeHeight - 160
    self.isFeed=0
    self.guangSpTb_lfet={}
    self.iconBtnTb_lfet={}
    self.guangLbTb_lfet={}
    self.guangSpTb_right={}
    self.iconBtnTb_right={}
    self.guangLbTb_right={}

    self:initInfo()
    if self.appear > 1 then
        self:initBottom2()
        self:initAward2()
    else
        self:initBottom()
        self:initAward()
    end
    self:updateUI()
end

function acBeerfestivalTab1:initInfo()
    local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg
    if self.appear > 1 then
        xxBkg = CCSprite:create("public/acBeerDay_bkg_v"..self.appear..".jpg")
        xxBkg:setAnchorPoint(ccp(0.5,1))
        xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY))
        if G_isIphone5()==true then
            xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY-60))
        elseif G_isIphoneX() == true then
            xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY-titileH))
        else
            xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY))
        end
        if xxBkg:getContentSize().height < xxBkg:getPositionY() - 22 then
            local addBg = LuaCCScale9Sprite:createWithSpriteFrameName("acBeerDay_addBg_v"..self.appear..".png",CCRect(4, 3, 1, 2),function()end)
            addBg:setContentSize(CCSizeMake(xxBkg:getContentSize().width,xxBkg:getPositionY()- 22 -xxBkg:getContentSize().height))
            addBg:setAnchorPoint(ccp(0,1))
            addBg:setPosition(ccp(0,0))
            xxBkg:addChild(addBg)
        end
    else
        xxBkg = CCSprite:create("public/acBeerDay_bkg.jpg")
        xxBkg:setScaleY((G_VisibleSizeHeight-180)/xxBkg:getContentSize().height)
        xxBkg:setAnchorPoint(ccp(0.5,1))
        xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, self.posY))
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bgLayer:addChild(xxBkg)

    self.bgSp = xxBkg

    local backSprie
    if self.appear > 1 then
        backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),function()end)
    else
        backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    end
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setOpacity(180)
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie,2)

    self.titleBg = backSprie

    if self.appear > 1 then
        local timeTime = GetTTFLabel(getlocal("activity_timeLabel")..":"..acBeerfestivalVoApi:getTimeStr(),G_getLS(24,20))
        timeTime:setAnchorPoint(ccp(0.5,0.5))
        timeTime:setColor(G_ColorYellow2)
        timeTime:setPosition(ccp(titleW*0.5, titileH -35))
        backSprie:addChild(timeTime,3)
    else
        local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
        timeTime:setAnchorPoint(ccp(0.5,1))
        timeTime:setColor(G_ColorYellowPro)
        timeTime:setPosition(ccp(titleW*0.5, titileH -10))
        backSprie:addChild(timeTime,3)
        local vo = acBeerfestivalVoApi:getAcVo()
        if vo then
          local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
          local timeLb=GetTTFLabel(timeStr,24)
          timeLb:setAnchorPoint(ccp(0.5,1))
          timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
          backSprie:addChild(timeLb,3)
          timeLb:setColor(G_ColorYellow)
        end
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_beerfestival_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"","\n",getlocal("ac_beerfestival_info4"),"\n",getlocal("ac_beerfestival_info3"),"\n",getlocal("ac_beerfestival_info2"),"\n",getlocal("ac_beerfestival_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acBeerfestivalTab1:initAward()
    local vo=acBeerfestivalVoApi:getAcVo()
    local allLen=SizeOfTable(vo.reward_t1)
    local startY=G_VisibleSizeHeight-430
    if G_isIphone5()==true or G_isIphoneX() == true then
        startY=startY-50
    end

    local desclb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab10"),25,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desclb:setAnchorPoint(ccp(0.5,1))
    desclb:setColor(G_ColorYellow)
    desclb:setPosition(ccp(G_VisibleSizeWidth*0.5,startY+120))
    self.bgLayer:addChild(desclb)

    local tongBkg = CCSprite:createWithSpriteFrameName("acBeerDay_bkg3.png")
    tongBkg:setAnchorPoint(ccp(0.5,1))
    tongBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,startY+30))
    self.bgLayer:addChild(tongBkg)

    local scx=1.2
    local scx2=0.8
    local leftMidX=tongBkg:getContentSize().width*0.5-70
    local rightMidX=tongBkg:getContentSize().width*0.5+70

    local prBkg1 = CCSprite:createWithSpriteFrameName("acBeerDay_proBkg.png")
    prBkg1:setAnchorPoint(ccp(0.5,0))
    prBkg1:setPosition(ccp(leftMidX,30))
    tongBkg:addChild(prBkg1)

    local pr1 = CCSprite:createWithSpriteFrameName("acBeerDay_pro1.png")
    pr1:setAnchorPoint(ccp(0.5,0))
    pr1:setPosition(ccp(leftMidX,35))
    tongBkg:addChild(pr1,2)
    self.pr1=pr1

    local prBkg2 = CCSprite:createWithSpriteFrameName("acBeerDay_proBkg.png")
    prBkg2:setAnchorPoint(ccp(0.5,0))
    prBkg2:setPosition(ccp(rightMidX,30))
    tongBkg:addChild(prBkg2)

    local pr2 = CCSprite:createWithSpriteFrameName("acBeerDay_pro2.png")
    pr2:setAnchorPoint(ccp(0.5,0))
    pr2:setPosition(ccp(rightMidX,35))
    tongBkg:addChild(pr2,2)
    self.pr2=pr2

    local lbBkg1 = CCSprite:createWithSpriteFrameName("acBeerDay_lbBkg.png")
    lbBkg1:setAnchorPoint(ccp(0.5,0))
    lbBkg1:setScaleX(scx)
    lbBkg1:setPosition(ccp(leftMidX-5,-10))
    tongBkg:addChild(lbBkg1)

    local lb1 = GetTTFLabel(getlocal("ac_beerfestival_lab13",{100}),22)
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setColor(G_ColorYellowPro)
    lb1:setScaleX(scx2)
    lb1:setPosition(ccp(lbBkg1:getContentSize().width*0.5,lbBkg1:getContentSize().height*0.5))
    lbBkg1:addChild(lb1)
    self.lb1=lb1

    local lbBkg2 = CCSprite:createWithSpriteFrameName("acBeerDay_lbBkg.png")
    lbBkg2:setAnchorPoint(ccp(0.5,0))
    lbBkg2:setScaleX(scx)
    lbBkg2:setPosition(ccp(rightMidX+5,-10))
    tongBkg:addChild(lbBkg2)

    local lb2 = GetTTFLabel(getlocal("ac_beerfestival_lab14",{100}),22)
    lb2:setAnchorPoint(ccp(0.5,0.5))
    lb2:setScaleX(scx2)
    lb2:setColor(G_ColorYellowPro)
    lb2:setPosition(ccp(lbBkg2:getContentSize().width*0.5,lbBkg2:getContentSize().height*0.5))
    lbBkg2:addChild(lb2)
    self.lb2=lb2

    local function showAward(isLeft,idx)
        local curNum=isLeft and vo.t1 or vo.t2
        local award=isLeft and vo.reward_t1 or vo.reward_t2
        local needNum=vo.stages[idx]
        local btnStr
        local sureFun
        local leftNum=isLeft and 1 or 2
        local isDraw=vo.beer[idx][leftNum]==0
        if curNum>=needNum and isDraw then
            btnStr=getlocal("superEquipLimit_tab1_drawBtn")
            local function suf()
                local function realSwitchSubTab(fn,data)
                    self:getReward(fn,data)
                end
                socketHelper:beerfestival_stagereward(idx,isLeft and 1 or 2,realSwitchSubTab)
            end
            sureFun=suf
        end
        --阶段奖励展示
        local nameStr=isLeft and getlocal("ac_beerfestival_item_name_1") or getlocal("ac_beerfestival_item_name_2")
        G_showReward(award[idx],self.layerNum+1,CCSizeMake(600,500),true,getlocal("ac_beerfestival_lab6",{needNum,nameStr}),"",btnStr,sureFun)
    end

    local vo = acBeerfestivalVoApi:getAcVo()
    local stages=vo.stages
    local len=SizeOfTable(stages)
    local maxNum=stages[len]

    for k,v in pairs(vo.reward_t1) do
        local sy=startY+stages[k]/maxNum*200-200
        local sp=CCNode:create()
        sp:setPosition(30,sy)
        self.bgLayer:addChild(sp)
        self:addAward(sp,showAward,k,true)

        if k<len then
            local kedu1 = CCSprite:createWithSpriteFrameName("acBeerDay_kedu.png")
            kedu1:setAnchorPoint(ccp(0.5,0))
            kedu1:setPosition(ccp(leftMidX+95,sy+30))
            self.bgLayer:addChild(kedu1,5)
        end
    end

    for k,v in pairs(vo.reward_t2) do
        local sy=startY+stages[k]/maxNum*200-200
        local sp=CCNode:create()
        sp:setPosition(G_VisibleSizeWidth-65,sy)
        self.bgLayer:addChild(sp)
        self:addAward(sp,showAward,k,false)

        if k<len then
            local kedu1 = CCSprite:createWithSpriteFrameName("acBeerDay_kedu.png")
            kedu1:setAnchorPoint(ccp(0.5,0))
            kedu1:setPosition(ccp(rightMidX+95,sy+30))
            self.bgLayer:addChild(kedu1,5)
        end
    end


end

function acBeerfestivalTab1:addAward(cellBkg,callFun,idx,isLeft)
    local function callHandler(fn,tag)
        callFun(isLeft,idx)
    end
    local scale=0.35
    local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    guangSp:setAnchorPoint(ccp(0.5,0.5))
    guangSp:setPosition(ccp(20,20))
    guangSp:setScale(scale)
    cellBkg:addChild(guangSp,2)

    local iconBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",callHandler,idx,"",25,11)
    iconBtn:setAnchorPoint(ccp(0.5,0.5))
    iconBtn:setScale(scale)
    local iconMenu=CCMenu:createWithItem(iconBtn)
    iconMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    iconMenu:setPosition(ccp(20,20))
    cellBkg:addChild(iconMenu,3)

    local lbBkg = CCSprite:createWithSpriteFrameName("acBeerDay_itemBkg.png")
    cellBkg:addChild(lbBkg)

    local lb
    if isLeft then
        lbBkg:setAnchorPoint(ccp(0,0))
        lbBkg:setPosition(ccp(30,3))

        lb=GetTTFLabelWrap("1000",22,CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0,0))
        lb:setPosition(ccp(60,5))
    else
        lbBkg:setFlipX(true)
        lbBkg:setAnchorPoint(ccp(1,0))
        lbBkg:setPosition(ccp(5,3))

        lb=GetTTFLabelWrap("1000",22,CCSizeMake(160,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(-20,5))
    end
    cellBkg:addChild(lb)

    if isLeft then
        self.guangSpTb_lfet[idx]=guangSp
        self.iconBtnTb_lfet[idx]=iconBtn
        self.guangLbTb_lfet[idx]=lb
    else
        self.guangSpTb_right[idx]=guangSp
        self.iconBtnTb_right[idx]=iconBtn
        self.guangLbTb_right[idx]=lb
    end
    
end

function acBeerfestivalTab1:initAward2()
    local vo=acBeerfestivalVoApi:getAcVo()
    local allLen=SizeOfTable(vo.reward_t1)
    local startY=self.bgSp:getPositionY()-211

    local tongBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
    tongBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,358))
    tongBkg:setAnchorPoint(ccp(0.5,1))
    tongBkg:setPosition(ccp(G_VisibleSizeWidth*0.5,startY))
    self.bgLayer:addChild(tongBkg)
    tongBkg:setOpacity(0)

    local desclbY = startY + (self.titleBg:getPositionY()-self.titleBg:getContentSize().height-startY)*0.5

    local desclb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab10"),G_getLS(20,18),CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    desclb:setAnchorPoint(ccp(0.5,0.5))
    desclb:setColor(G_ColorYellow2)
    desclb:setPosition(ccp(G_VisibleSizeWidth*0.5,desclbY))
    self.bgLayer:addChild(desclb)

    local leftMidX=tongBkg:getContentSize().width*0.5-69
    local rightMidX=tongBkg:getContentSize().width*0.5+67

    local pr1 = CCSprite:createWithSpriteFrameName("acBeerDay_pro1_v"..self.appear..".png")
    pr1:setAnchorPoint(ccp(0.5,0))
    pr1:setPosition(ccp(leftMidX,19))
    tongBkg:addChild(pr1,2)
    self.pr1=pr1

    local pr2 = CCSprite:createWithSpriteFrameName("acBeerDay_pro2_v"..self.appear..".png")
    pr2:setAnchorPoint(ccp(0.5,0))
    pr2:setPosition(ccp(rightMidX,19))
    tongBkg:addChild(pr2,2)
    self.pr2=pr2

    local lbBkgY = desclbY - desclb:getContentSize().height*0.5 - 35

    local lbBkg1 = CCSprite:createWithSpriteFrameName("acBeerDay_lbBkg_v"..self.appear..".png")
    lbBkg1:setAnchorPoint(ccp(0.5,0))
    lbBkg1:setPosition(ccp(leftMidX-50,lbBkgY))
    self.bgLayer:addChild(lbBkg1)

    local lb1 = GetTTFLabel(getlocal("ac_beerfestival_lab13",{100}),G_getLS(20,18))
    lb1:setAnchorPoint(ccp(0.5,0.5))
    lb1:setPosition(ccp(lbBkg1:getContentSize().width*0.5,lbBkg1:getContentSize().height*0.5))
    lbBkg1:addChild(lb1)
    self.lb1=lb1

    local lbBkg2 = CCSprite:createWithSpriteFrameName("acBeerDay_lbBkg_v"..self.appear..".png")
    lbBkg2:setAnchorPoint(ccp(0.5,0))
    lbBkg2:setPosition(ccp(rightMidX+50,lbBkgY))
    self.bgLayer:addChild(lbBkg2)

    local lb2 = GetTTFLabel(getlocal("ac_beerfestival_lab14",{100}),G_getLS(20,18))
    lb2:setAnchorPoint(ccp(0.5,0.5))
    lb2:setPosition(ccp(lbBkg2:getContentSize().width*0.5,lbBkg2:getContentSize().height*0.5))
    lbBkg2:addChild(lb2)
    self.lb2=lb2

    local function showAward(isLeft,idx)
        local curNum=isLeft and vo.t1 or vo.t2
        local award=isLeft and vo.reward_t1 or vo.reward_t2
        local needNum=vo.stages[idx]
        local btnStr
        local sureFun
        local leftNum=isLeft and 1 or 2
        local isDraw=vo.beer[idx][leftNum]==0
        if curNum>=needNum and isDraw then
            btnStr=getlocal("superEquipLimit_tab1_drawBtn")
            local function suf()
                local function realSwitchSubTab(fn,data)
                    self:getReward(fn,data)
                end
                socketHelper:beerfestival_stagereward(idx,isLeft and 1 or 2,realSwitchSubTab)
            end
            sureFun=suf
        end
        --阶段奖励展示
        local nameStr=isLeft and getlocal("ac_beerfestival_item_name_1") or getlocal("ac_beerfestival_item_name_2")
        G_showReward(award[idx],self.layerNum+1,CCSizeMake(600,500),true,getlocal("ac_beerfestival_lab6",{needNum,nameStr}),"",btnStr,sureFun)
    end

    local stages=vo.stages
    local len=SizeOfTable(stages)
    local maxNum=stages[len]

    -- local hTb = {42,84}
    for k,v in pairs(vo.reward_t1) do
        local sy=startY - tongBkg:getContentSize().height + pr1:getPositionY() + 35 + (k-1) * 83
        local sp=CCSprite:createWithSpriteFrameName("acBeerDay_itemBkg_v"..self.appear..".png")
        sp:setAnchorPoint(ccp(0,0))
        sp:setPosition(60,sy)
        self.bgLayer:addChild(sp)
        self:addAward2(sp,showAward,k,true)
    end

    for k,v in pairs(vo.reward_t2) do
        local sy=startY - tongBkg:getContentSize().height + pr2:getPositionY() + 35 + (k-1) * 83
        local sp=CCSprite:createWithSpriteFrameName("acBeerDay_itemBkg_v"..self.appear..".png")
        sp:setFlipX(true)
        sp:setAnchorPoint(ccp(1,0))
        sp:setPosition(G_VisibleSizeWidth-60,sy)
        self.bgLayer:addChild(sp)
        self:addAward2(sp,showAward,k,false)
    end
end

function acBeerfestivalTab1:addAward2(cellBkg,callFun,idx,isLeft)
    local function callHandler(fn,tag)
        callFun(isLeft,idx)
    end
    local iconPic = "acBeerDay_box"..idx.."_v"..self.appear..".png"

    local guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    guangSp:setAnchorPoint(ccp(0.5,0.5))
    guangSp:setPosition(ccp(10,20))
    guangSp:setScale(0.6)
    cellBkg:addChild(guangSp,2)

    local iconBtn=GetButtonItem(iconPic,iconPic,iconPic,callHandler,idx,"",25,11)
    iconBtn:setAnchorPoint(ccp(0.5,0.5))
    local iconMenu=CCMenu:createWithItem(iconBtn)
    iconMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    iconMenu:setPosition(ccp(10,20))
    cellBkg:addChild(iconMenu,3)
    local lb
    if isLeft then
        lb=GetTTFLabel("1000",G_t26)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(125,3))
    else
        guangSp:setPositionX(cellBkg:getContentSize().width-10)
        iconMenu:setPositionX(cellBkg:getContentSize().width-10)

        lb=GetTTFLabel("1000",G_t26)
        lb:setAnchorPoint(ccp(0,0))
        lb:setPosition(ccp(30,3))
    end
    cellBkg:addChild(lb)

    if isLeft then
        self.guangSpTb_lfet[idx]=guangSp
        self.iconBtnTb_lfet[idx]=iconBtn
        self.guangLbTb_lfet[idx]=lb
    else
        self.guangSpTb_right[idx]=guangSp
        self.iconBtnTb_right[idx]=iconBtn
        self.guangLbTb_right[idx]=lb
    end
    
end

function acBeerfestivalTab1:initBottom()
    local vo=acBeerfestivalVoApi:getAcVo()
    local btnSy=80

    local function feedClkHandler(tag,object)
        local function sendFeedCallback()
            local function realSwitchSubTab(fn,data)
                self:getReward(fn,data)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
            end
            if self.isFeed==0 then
                socketHelper:beerfestival_fbreward(realSwitchSubTab)
            end            
        end
        -- local message=getlocal("beerFeed")
        -- G_sendFeed(1,sendFeedCallback,message)
        
        local function feedFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                self.isFeed=sData.data.fb
                local url=sData.data.url
                
                local function goFeed()
                    if  FBSdkHelper~=nil and url then
                        local title=platFormCfg.feedTitle
                        if type(title)==type(table) then
                             title=title[G_getCurChoseLanguage()]
                        end
                        local content=""
                        local gameUrl=url
                        local picUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
                        FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
                    end
                end
                if self.isFeed==1 then
                    goFeed()
                else
                    local vo=acBeerfestivalVoApi:getAcVo()
                    local awardStr=""
                    local atb=FormatItem(vo.fbreward,true,true)
                    for k,v in pairs(atb) do
                        awardStr=awardStr..v.name.." x"..v.num.."  "
                    end
                    local feedStr=getlocal("ac_beerfestival_lab15",{awardStr})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFeed,getlocal("dialog_title_prompt"),feedStr,nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                end
            end
        end
        socketHelper:beerfestival_fbURL(feedFun)
    end
    local feedBtn=GetButtonItem("acBeerDay_fbBtn1.png","acBeerDay_fbBtn2.png","acBeerDay_fbBtn2.png",feedClkHandler)
    feedBtn:setAnchorPoint(ccp(0,0))
    local feedMenu=CCMenu:createWithItem(feedBtn)
    feedMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    feedMenu:setPosition(ccp(50, btnSy))
    self.bgLayer:addChild(feedMenu)

    local feedBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab11"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    feedBtnLb:setAnchorPoint(ccp(0.5,1))
    feedBtnLb:setPosition(ccp(96,btnSy))
    self.bgLayer:addChild(feedBtnLb)

    local function rewardFun()
        G_showReward(vo.reward_big,self.layerNum+1,CCSizeMake(600,700),true,getlocal("ac_beerfestival_lab12"),"")
    end
    local rewardBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardFun)
    rewardBtn:setAnchorPoint(ccp(1,0))
    rewardBtn:setScale(0.7)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth-50,btnSy))
    self.bgLayer:addChild(rewardMenu,2)

    local rewardBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab12"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardBtnLb:setAnchorPoint(ccp(0.5,1))
    rewardBtnLb:setPosition(ccp(G_VisibleSizeWidth-96,btnSy))
    self.bgLayer:addChild(rewardBtnLb)

    local function bigFun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_finalgift(realSwitchSubTab)
    end
    local bigBtn=GetButtonItem("acBeerDay_btn.png","acBeerDay_btn.png","acBeerDay_btn.png",bigFun,2,getlocal("ac_beerfestival_lab7"),20)
    bigBtn:setAnchorPoint(ccp(0.5,0))
    bigBtn:setScale(1.2)
    local bigMenu=CCMenu:createWithItem(bigBtn)
    bigMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    bigMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,btnSy-20))
    self.bgLayer:addChild(bigMenu,2)
    self.bigBtn=bigBtn

    local function t1Fun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_contribute(1,vo.myT1,realSwitchSubTab)
    end

    local addh5=100
    if G_isIphone5()==true or G_isIphoneX() == true then
        addh5=160
    end
    local btnx1=G_VisibleSizeWidth*0.5-100
    local btny=btnSy+addh5
    local midY=btny+80

    local t1Btn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",t1Fun,0,getlocal("ac_beerfestival_lab8"),25,11)
    t1Btn:setAnchorPoint(ccp(0.5,0))
    local t1Menu=CCMenu:createWithItem(t1Btn)
    t1Menu:setTouchPriority(-(self.layerNum-1)*20-3)
    t1Menu:setPosition(ccp(btnx1,btny))
    self.bgLayer:addChild(t1Menu)
    self.t1Btn=t1Btn

    local icon_beer1=CCSprite:createWithSpriteFrameName("acBeerDay_icon3.png");
    icon_beer1:setScale(0.5)
    icon_beer1:setAnchorPoint(ccp(1,0))
    icon_beer1:setPosition(btnx1-5,midY-5)
    self.bgLayer:addChild(icon_beer1)

    local lb_beer1 = GetTTFLabel(vo.myT1,25)
    lb_beer1:setAnchorPoint(ccp(0,0))
    lb_beer1:setPosition(ccp(btnx1,midY))
    self.bgLayer:addChild(lb_beer1)
    self.lb_beer1=lb_beer1

    local function t2Fun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_contribute(2,vo.myT2,realSwitchSubTab)
    end

    local btnx2=G_VisibleSizeWidth*0.5+100
    local t2Btn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",t2Fun,0,getlocal("ac_beerfestival_lab9"),25,11)
    t2Btn:setAnchorPoint(ccp(0.5,0))
    local t2Menu=CCMenu:createWithItem(t2Btn)
    t2Menu:setTouchPriority(-(self.layerNum-1)*20-3)
    t2Menu:setPosition(ccp(btnx2,btny))
    self.bgLayer:addChild(t2Menu)
    self.t2Btn=t2Btn

    local icon_beer2=CCSprite:createWithSpriteFrameName("acBeerDay_icon4.png");
    icon_beer2:setScale(0.5)
    icon_beer2:setAnchorPoint(ccp(1,0))
    icon_beer2:setPosition(btnx2-5,midY-5)
    self.bgLayer:addChild(icon_beer2)
    self.lb_beer2=lb_beer2

    local lb_beer2 = GetTTFLabel(vo.myT2,25)
    lb_beer2:setAnchorPoint(ccp(0,0))
    lb_beer2:setPosition(ccp(btnx2,midY))
    self.bgLayer:addChild(lb_beer2)
    self.lb_beer2=lb_beer2
end

function acBeerfestivalTab1:initBottom2()
    local vo=acBeerfestivalVoApi:getAcVo()
    local btnSy=60
    if G_isIphone5()==true or G_isIphoneX() == true then
        btnSy=80
    end

    local function feedClkHandler(tag,object)
        local function sendFeedCallback()
            local function realSwitchSubTab(fn,data)
                self:getReward(fn,data)
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
            end
            if self.isFeed==0 then
                socketHelper:beerfestival_fbreward(realSwitchSubTab)
            end            
        end
        -- local message=getlocal("beerFeed")
        -- G_sendFeed(1,sendFeedCallback,message)
        
        local function feedFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                self.isFeed=sData.data.fb
                local url=sData.data.url
                
                local function goFeed()
                    if  FBSdkHelper~=nil and url then
                        local title=platFormCfg.feedTitle
                        if type(title)==type(table) then
                             title=title[G_getCurChoseLanguage()]
                        end
                        local content=""
                        local gameUrl=url
                        local picUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
                        FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
                    end
                end
                if self.isFeed==1 then
                    goFeed()
                else
                    local vo=acBeerfestivalVoApi:getAcVo()
                    local awardStr=""
                    local atb=FormatItem(vo.fbreward,true,true)
                    for k,v in pairs(atb) do
                        awardStr=awardStr..v.name.." x"..v.num.."  "
                    end
                    local feedStr=getlocal("ac_beerfestival_lab15",{awardStr})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFeed,getlocal("dialog_title_prompt"),feedStr,nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                end
            end
        end
        socketHelper:beerfestival_fbURL(feedFun)
    end
    local feedBtn=GetButtonItem("acBeerDay_fbBtn1.png","acBeerDay_fbBtn2.png","acBeerDay_fbBtn2.png",feedClkHandler)
    feedBtn:setAnchorPoint(ccp(0,0))
    local feedMenu=CCMenu:createWithItem(feedBtn)
    feedMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    feedMenu:setPosition(ccp(50, btnSy))
    self.bgLayer:addChild(feedMenu)

    local feedBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab11"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    feedBtnLb:setAnchorPoint(ccp(0.5,1))
    feedBtnLb:setPosition(ccp(96,btnSy))
    self.bgLayer:addChild(feedBtnLb)

    local function rewardFun()
        G_showReward(vo.reward_big,self.layerNum+1,CCSizeMake(600,700),true,getlocal("ac_beerfestival_lab12"),"")
    end
    local rewardBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardFun)
    rewardBtn:setAnchorPoint(ccp(1,0))
    rewardBtn:setScale(0.7)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    rewardMenu:setPosition(ccp(G_VisibleSizeWidth-50,btnSy))
    self.bgLayer:addChild(rewardMenu,2)

    local rewardBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab12"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardBtnLb:setAnchorPoint(ccp(0.5,1))
    rewardBtnLb:setPosition(ccp(G_VisibleSizeWidth-96,btnSy))
    self.bgLayer:addChild(rewardBtnLb)

    local function bigFun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_finalgift(realSwitchSubTab)
    end
    local bigBtn=GetButtonItem("acBeerDay_v"..self.appear.."_btn.png","acBeerDay_v"..self.appear.."_btnDown.png","acBeerDay_v"..self.appear.."_btnDown.png",bigFun,2,getlocal("ac_beerfestival_lab7"),20)
    bigBtn:setAnchorPoint(ccp(0.5,0))
    local bigMenu=CCMenu:createWithItem(bigBtn)
    bigMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    bigMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,btnSy-20))
    self.bgLayer:addChild(bigMenu,2)
    self.bigBtn=bigBtn

    local function t1Fun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_contribute(1,vo.myT1,realSwitchSubTab)
    end

    local addh5=90
    if G_isIphone5()==true or G_isIphoneX() == true then
        addh5=160
    end
    local btnx1=120
    local btnx2=G_VisibleSizeWidth-120

    local btny=btnSy+addh5
    local midY=btny+76

    local t1Btn=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",t1Fun,0,getlocal("ac_beerfestival_lab8"),25,11)
    t1Btn:setAnchorPoint(ccp(0.5,0))
    local t1Menu=CCMenu:createWithItem(t1Btn)
    t1Menu:setTouchPriority(-(self.layerNum-1)*20-3)
    t1Menu:setPosition(ccp(btnx1,btny))
    self.bgLayer:addChild(t1Menu)
    self.t1Btn=t1Btn

    local lb_beer1Bg = CCSprite:createWithSpriteFrameName("acBeerDay_lbBg.png")
    lb_beer1Bg:setAnchorPoint(ccp(0.5,0))
    lb_beer1Bg:setPosition(ccp(btnx1,midY))
    self.bgLayer:addChild(lb_beer1Bg)

    local icon_beer1=CCSprite:createWithSpriteFrameName("acBeerDay_icon3.png");
    icon_beer1:setScale(0.5)
    icon_beer1:setAnchorPoint(ccp(1,0.5))
    icon_beer1:setPosition(lb_beer1Bg:getContentSize().width*0.5-5,lb_beer1Bg:getContentSize().height*0.5)
    lb_beer1Bg:addChild(icon_beer1)

    self.lb_beer1 = GetTTFLabel(vo.myT1,25)
    self.lb_beer1:setAnchorPoint(ccp(0,0.5))
    self.lb_beer1:setPosition(ccp(lb_beer1Bg:getContentSize().width*0.5,lb_beer1Bg:getContentSize().height*0.5))
    lb_beer1Bg:addChild(self.lb_beer1)

    local function t2Fun()
        local function realSwitchSubTab(fn,data)
            self:getReward(fn,data)
        end
        socketHelper:beerfestival_contribute(2,vo.myT2,realSwitchSubTab)
    end
    local t2Btn=GetButtonItem("common_cb_btn.png","common_cb_btnDown.png","common_cb_btnDown.png",t2Fun,0,getlocal("ac_beerfestival_lab9"),25,11)
    t2Btn:setAnchorPoint(ccp(0.5,0))
    local t2Menu=CCMenu:createWithItem(t2Btn)
    t2Menu:setTouchPriority(-(self.layerNum-1)*20-3)
    t2Menu:setPosition(ccp(btnx2,btny))
    self.bgLayer:addChild(t2Menu)
    self.t2Btn=t2Btn

    local lb_beer2Bg = CCSprite:createWithSpriteFrameName("acBeerDay_lbBg.png")
    lb_beer2Bg:setAnchorPoint(ccp(0.5,0))
    lb_beer2Bg:setPosition(ccp(btnx2-5,midY))
    self.bgLayer:addChild(lb_beer2Bg)

    local icon_beer2=CCSprite:createWithSpriteFrameName("acBeerDay_icon4.png");
    icon_beer2:setScale(0.5)
    icon_beer2:setAnchorPoint(ccp(1,0.5))
    icon_beer2:setPosition(lb_beer2Bg:getContentSize().width*0.5-5,lb_beer2Bg:getContentSize().height*0.5)
    lb_beer2Bg:addChild(icon_beer2)

    self.lb_beer2 = GetTTFLabel(vo.myT2,25)
    self.lb_beer2:setAnchorPoint(ccp(0,0.5))
    self.lb_beer2:setPosition(ccp(lb_beer2Bg:getContentSize().width*0.5,lb_beer2Bg:getContentSize().height*0.5))
    lb_beer2Bg:addChild(self.lb_beer2)
end

function acBeerfestivalTab1:getReward(fn,data)
    local ret,sData=base:checkServerData(data)
    if ret==true and sData.data.beerfestival then
        acBeerfestivalVoApi:updata(sData.data.beerfestival)
        self:updateUI()

        local rewardTb=sData.data.reward
        local rdTb={}
        for k,v in pairs(rewardTb) do
            local rd=FormatItem(v)[1]
            table.insert(rdTb,rd)
            G_addPlayerAward(rd.type, rd.key, rd.id,tonumber(rd.num),nil,true)
        end
        G_showRewardTip(rdTb,true)
    end
end

function acBeerfestivalTab1:updateUI()
    local vo = acBeerfestivalVoApi:getAcVo()
    local stages=vo.stages
    local len=SizeOfTable(stages)
    local maxNum=stages[len]

    if vo.t1>=maxNum and vo.t2>=maxNum and vo.bigIsDraw==0 then
        self.bigBtn:setEnabled(true)
    else
        self.bigBtn:setEnabled(false)
    end

    for i=1,len do
        local isDraw_left=vo.beer[i][1]==1
        self.iconBtnTb_lfet[i]:setColor(G_ColorGray)
        self.guangSpTb_lfet[i]:setVisible(false)

        if isDraw_left==false then
            self.iconBtnTb_lfet[i]:setColor(G_ColorWhite)
            if vo.t1>=stages[i] then
                self.guangSpTb_lfet[i]:setVisible(true)
            end
        end
        -- local curNum_left=math.min(vo.t1,stages[i])
        self.guangLbTb_lfet[i]:setString(stages[i])

        local isDraw_right=vo.beer[i][2]==1
        self.iconBtnTb_right[i]:setColor(G_ColorGray)
        self.guangSpTb_right[i]:setVisible(false)

        if isDraw_right==false then
            self.iconBtnTb_right[i]:setColor(G_ColorWhite)
            if vo.t2>=stages[i] then
                self.guangSpTb_right[i]:setVisible(true)
            end
        end
        -- local curNum_right=math.min(vo.t2,stages[i])
        self.guangLbTb_right[i]:setString(stages[i])
    end

    self.lb1:setString(getlocal("ac_beerfestival_lab13",{vo.t1}))
    self.lb2:setString(getlocal("ac_beerfestival_lab14",{vo.t2}))

    self.lb_beer1:setString(vo.myT1)
    self.lb_beer2:setString(vo.myT2)
    self.t1Btn:setEnabled(false)
    self.t2Btn:setEnabled(false)
    
    if vo.myT1>0 then
        self.t1Btn:setEnabled(true)
    end

    if vo.myT2>0 then
        self.t2Btn:setEnabled(true)
    end

    local curNum_left=math.min(vo.t1,maxNum)
    local proNum=curNum_left/maxNum
    local rect1=self.pr1:getTextureRect()
    local realH = 0
    if self.appear > 1 then
        for i=1,len do
            if curNum_left>=stages[i] then
                if i > 1 then
                    realH = realH + 83
                else
                    realH = realH + 50
                end
            else
                local preNeed = 0
                if i > 1 then
                    preNeed = stages[i-1]
                end
                if curNum_left > preNeed then
                    if i > 1 then
                        realH = realH + ((curNum_left - preNeed)/(stages[i] - preNeed)) * 83
                    else
                        realH = realH + ((curNum_left - preNeed)/(stages[i] - preNeed)) * 50
                    end
                end
                break
            end
        end
    else
        realH = 200*proNum
    end
    -- print("~~~~~~~~~~~realH： ", realH)
    local rect11=CCRect(rect1.origin.x,rect1.origin.y,rect1.size.width,realH)
    self.pr1:setTextureRect(rect11,true,rect11.size)

    local curNum_right=math.min(vo.t2,maxNum)
    local proNum2=curNum_right/maxNum
    local rect2=self.pr2:getTextureRect()
    local realH = 0
    if self.appear > 1 then
        for i=1,len do
            if curNum_right>=stages[i] then
                if i > 1 then
                    realH = realH + 83
                else
                    realH = realH + 50
                end
            else
                local preNeed = 0
                if i > 1 then
                    preNeed = stages[i-1]
                end
                if curNum_right > preNeed then
                    if i > 1 then
                        realH = realH + ((curNum_right - preNeed)/(stages[i] - preNeed)) * 83
                    else
                        realH = realH + ((curNum_right - preNeed)/(stages[i] - preNeed)) * 50
                    end
                end
                break
            end
        end
    else
        realH = 200*proNum2
    end
    -- print("~~~~~~~~~~~realH： ", realH)
    local rect22=CCRect(rect2.origin.x,rect2.origin.y,rect2.size.width,realH)
    self.pr2:setTextureRect(rect22,true,rect22.size)
end

function acBeerfestivalTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.appear = nil
    self.pr1 = nil
    self.pr2 = nil
    self.posY=nil
    self.isFeed=nil
    self.guangSpTb_lfet=nil
    self.iconBtnTb_lfet=nil
    self.guangLbTb_lfet=nil
    self.guangSpTb_right=nil
    self.iconBtnTb_right=nil
    self.guangLbTb_right=nil
    self.bgSp = nil
    self.titleBg = nil
    self.lb1 = nil
    self.lb2 = nil
    self.lb_beer1 = nil
    self.lb_beer2 = nil
    self.t1Btn = nil
    self.t2Btn = nil
end