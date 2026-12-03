acDresstreeTab1 ={}
function acDresstreeTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acDresstreeTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acDresstreeTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg=CCSprite:create("public/acDresstreeBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setScaleY((G_VisibleSizeHeight-190)/upBg:getContentSize().height)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(upBg)

    self.isFeed=0
    self.isPlaying=false

    self:initTitle()
    self:initBtn()
    self:initAward()
    self:updateUI()
end

function acDresstreeTab1:initAward()
    local vo=acDresstreeVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-350
    if G_isIphone5()==false then
        sy=sy+30
    end
    local sx=80
    local function awardShowFun(a1,a2,tag)
        local award=nil
        local award2=nil
        local titleStr=getlocal("ac_dresstree_award_title"..tag)
        local titleStr2=nil
        award=vo.poolTb[tag]
        if tag==4 then
            award=vo.giftTb[tag].gift
        else
            titleStr2=getlocal("ac_dresstree_award_title"..tag..tag)
            award2=vo.giftTb[tag].gift
        end
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"",nil,nil,titleStr2,award2)
    end

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_black_bkg.png",CCRect(2, 2, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(200,90))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth-sx-50,sy+26))
    self.bgLayer:addChild(backSprie)

    local awardLb=GetTTFLabel(getlocal("ac_dresstree_lb4"),20)
    awardLb:setAnchorPoint(ccp(0.5,1))
    awardLb:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-5))
    backSprie:addChild(awardLb)

    self.fenLbTb={}
    local iconTb=FormatItem(vo.candyGet)
    for i2=1,3 do
        local btn = LuaCCSprite:createWithSpriteFrameName("acDresstree_itemBkg.png",awardShowFun)
        btn:setScale(55/btn:getContentSize().width)
        btn:setAnchorPoint(ccp(0,0))
        btn:setTag(i2)
        btn:setTouchPriority(-(self.layerNum-1)*20-3)
        btn:setPosition(ccp(12+60*(i2-1),5))
        backSprie:addChild(btn)

        local btn2 = LuaCCSprite:createWithSpriteFrameName(iconTb[i2].pic,function()end)
        btn2:setScale(55/btn2:getContentSize().width)
        btn2:setAnchorPoint(ccp(0.5,0.5))
        btn2:setPosition(ccp(btn:getContentSize().width*0.5,btn:getContentSize().height*0.5))
        btn:addChild(btn2)

        local lb=GetTTFLabel(vo["s"..i2],30)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(btn:getContentSize().width-10,5))
        btn:addChild(lb)
        self.fenLbTb[i2]=lb
    end

    local awardLb2=GetTTFLabelWrap(getlocal("ac_dresstree_lb3"),20,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardLb2:setAnchorPoint(ccp(0.5,1))
    awardLb2:setPosition(ccp(sx,sy-35))
    self.bgLayer:addChild(awardLb2)

    local totalBtn = LuaCCSprite:createWithSpriteFrameName("giftBox.png",awardShowFun)
    totalBtn:setScale(50/totalBtn:getContentSize().width)
    totalBtn:setAnchorPoint(ccp(0.5,1))
    totalBtn:setTag(4)
    totalBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    totalBtn:setPosition(ccp(sx,sy+20))
    self.bgLayer:addChild(totalBtn)
end

function acDresstreeTab1:initTitle()
    local addY=0
    if G_isIphone5()==false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_black_bkg.png",CCRect(2, 2, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acDresstreeVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_dresstree_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_dresstree_info4"),"\n",getlocal("ac_dresstree_info3"),"\n",getlocal("ac_dresstree_info2"),"\n",getlocal("ac_dresstree_info1")}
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

function acDresstreeTab1:initBtn()
    local vo=acDresstreeVoApi:getAcVo()

    local treeNode=CCNode:create()
    treeNode:setAnchorPoint(ccp(0,0))
    treeNode:setPosition(ccp(0,0))
    self.bgLayer:addChild(treeNode)

    local treeSy=100
    if G_isIphone5()==false then
        treeSy=60
    end
    local treeSp2 = CCSprite:createWithSpriteFrameName("acDresstree_tree.png");
    treeSp2:setAnchorPoint(ccp(0.5,0));
    treeSp2:setPosition(ccp(G_VisibleSizeWidth*0.5,treeSy))
    treeNode:addChild(treeSp2)

    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.dresstree then
                    acDresstreeVoApi:updateData(sData.data.dresstree)
                end
                if sData and sData.data and sData.data.dresstree and sData.data.dresstree.reward then
                    FormatItem2(sData.data.dresstree.reward,true,true)
                end
                self:updateUI()
            end

            if sData.ret==-1976 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage10007"),30)
                do return end
            end
        end

        local function drawFun()
            socketHelper:dresstree_gift(tag,getRawardCallback)--点亮
        end
        local function zhuangFun()
            socketHelper:dresstree_lottery(tag,getRawardCallback)--装扮
        end
        if tag==4 then
            drawFun()
        else
            for i=1,3 do
                if tag==i then
                    if vo["c"..tag]<vo.supportNeed[tag] then
                        zhuangFun()--未达到要求，装扮
                    else
                        if vo.drawTb[tag]==0 then
                            drawFun()--领取
                        else
                            zhuangFun()--领取完装扮
                        end
                    end
                end
            end
        end
    end 
    local iconTb=FormatItem(vo.candyGet)
    local tposTb={ccp(190, 425),ccp(194, 282),ccp(203, 158.5)}
    local posTb={ccp(74, 390),ccp(360, 287),ccp(-12, 155)}
    local treesPosTb={ccp(182,273.5),ccp(189,254),ccp(166.5,252)}
    self.lbTb={}
    self.btnTb={}
    self.proLbTb={}
    self.treesTb={}
    self.lightTb={}
    for i=1,3 do
        local lightSp = CCSprite:createWithSpriteFrameName("acDresstree_light"..i..".png");
        lightSp:setAnchorPoint(ccp(0.5,0.5));
        lightSp:setPosition(treesPosTb[i])
        treeSp2:addChild(lightSp)
        self.lightTb[i]=lightSp
    end

    for i=1,3 do
        local sbIdx=4-i
        --xxx
        local tSp1 = LuaCCSprite:createWithSpriteFrameName("acDresstree_tree"..i..".png",function()end);
        tSp1:setAnchorPoint(ccp(0.5,0.5));
        tSp1:setPosition(tposTb[i])
        treeSp2:addChild(tSp1,5)
        self.treesTb[i]=tSp1

        local proLbBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_black_bkg.png",CCRect(2, 2, 1, 1),function()end)
        proLbBkg:setContentSize(CCSizeMake(120,35))
        proLbBkg:setAnchorPoint(ccp(0.5,0.5));
        proLbBkg:setPosition(ccp(treeSp2:getContentSize().width*0.5,tposTb[i].y))
        treeSp2:addChild(proLbBkg,25)
        if i==1 then
            proLbBkg:setPosition(ccp(treeSp2:getContentSize().width*0.5,tposTb[i].y-35))
        end

        local proLb=GetTTFLabel(vo["c"..sbIdx].."/"..vo.supportNeed[sbIdx],25)
        proLb:setAnchorPoint(ccp(0.5,0.5))
        proLb:setPosition(ccp(proLbBkg:getContentSize().width*0.5,proLbBkg:getContentSize().height*0.5))
        proLbBkg:addChild(proLb,6)
        self.proLbTb[i]=proLb

        --yyy
        local function showItem()
            require "luascript/script/componet/propInfoDialog"
            propInfoDialog:create(sceneGame,iconTb[sbIdx],self.layerNum+1)
        end
        local sp = LuaCCSprite:createWithSpriteFrameName("acDresstree_itemBkg.png",showItem)
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setTouchPriority(-(self.layerNum-1)*20-4);
        sp:setPosition(posTb[i])
        treeSp2:addChild(sp,7)

        local sp2 = LuaCCSprite:createWithSpriteFrameName("acDresstree_point.png",function()end)
        sp2:setAnchorPoint(ccp(0,0.5))
        sp2:setPosition(sp:getPositionX()+sp:getContentSize().width*0.5,sp:getPositionY())
        treeSp2:addChild(sp2,8)
        if i==2 then
            sp2:setAnchorPoint(ccp(1,0.5))
            sp2:setFlipX(true)
            sp2:setPosition(sp:getPositionX()-sp:getContentSize().width*0.5,sp:getPositionY())
        end

        local spw=sp:getContentSize().width
        local sph=sp:getContentSize().height
        local itemSp = LuaCCSprite:createWithSpriteFrameName(iconTb[sbIdx].pic,function()end)
        itemSp:setScale(80/itemSp:getContentSize().width)
        itemSp:setAnchorPoint(ccp(0.5,0.5))
        itemSp:setPosition(ccp(spw*0.5,sph*0.5))
        sp:addChild(itemSp)

        local lb=GetTTFLabel(vo["dresstree_a"..(sbIdx)],25)
        lb:setAnchorPoint(ccp(1,0))
        lb:setPosition(ccp(sp:getContentSize().width-10,5))
        sp:addChild(lb)
        self.lbTb[i]=lb

        local btnItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,sbIdx,getlocal("ac_dresstree_btn1"),25,11)
        btnItem:setAnchorPoint(ccp(0.5,1))
        btnItem:setScale(0.6)
        local btn=CCMenu:createWithItem(btnItem);
        btn:setTouchPriority(-(self.layerNum-1)*20-4);
        btn:setPosition(ccp(sp:getPositionX(),sp:getPositionY()-sp:getContentSize().width*0.5))
        treeSp2:addChild(btn,9)
        self.btnTb[sbIdx]=btnItem
    end

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,4,getlocal("ac_dresstree_btn2"),25,11)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(320,35))
    self.bgLayer:addChild(btn2)
    self.allBtn=btnItem2

    if G_isGermony()==true then
        local function feedClkHandler(tag,object)
            local function sendFeedCallback()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.dresstree then
                        acDresstreeVoApi:updateData(sData.data.dresstree)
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
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
                end
                if self.isFeed==0 then
                    socketHelper:dresstree_fbreward(realSwitchSubTab)
                end  
            end
            
            local function feedFun(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    self.isFeed = sData.data.fb or 0
                    local url = sData.data.url
                    
                    local function goFeed()
                        if G_curPlatName() == "0" then
                            sendFeedCallback()
                        elseif FBSdkHelper ~= nil and url then
                            local title = platFormCfg.feedTitle
                            if type(title) == type(table) then
                                title = title[G_getCurChoseLanguage()]
                            end
                            local content = ""
                            local gameUrl = url
                            local picUrl = serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1, 10000)
                            FBSdkHelper:postFeed(title, content, G_getIsMustHttps(gameUrl), G_getIsMustHttps(picUrl), sendFeedCallback)
                        end
                    end
                    if self.isFeed == 1 then
                        goFeed()
                    else
                        local vo=acDresstreeVoApi:getAcVo()
                        local awardStr = ""
                        local atb = FormatItem(vo.fbreward, true, true)
                        for k, v in pairs(atb) do
                            awardStr = awardStr..v.name.." x"..v.num
                            
                            --德语的变态要求
                            if G_getCurChoseLanguage() == "de" then
                                if k == 1 then
                                    awardStr = awardStr..", "
                                elseif k == 2 then
                                    awardStr = awardStr.." und "
                                end
                            else
                                awardStr = awardStr.." "
                            end
                        end
                        local feedStr = getlocal("ac_beerfestival_lab15",{awardStr})
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFeed,getlocal("dialog_title_prompt"),feedStr,nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                    end
                end
            end
            socketHelper:dresstree_fbURL(feedFun)
        end
        local feedBtn=GetButtonItem("acBeerDay_fbBtn1.png","acBeerDay_fbBtn2.png","acBeerDay_fbBtn2.png",feedClkHandler)
        feedBtn:setAnchorPoint(ccp(1,0))
        local feedMenu=CCMenu:createWithItem(feedBtn)
        feedMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        feedMenu:setPosition(ccp(G_VisibleSizeWidth-50, 100))
        self.bgLayer:addChild(feedMenu)

        local feedBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab11"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        feedBtnLb:setAnchorPoint(ccp(0.5,1))
        feedBtnLb:setPosition(ccp(G_VisibleSizeWidth-96,100))
        self.bgLayer:addChild(feedBtnLb)
    end
end

function acDresstreeTab1:updateUI()
    local vo = acDresstreeVoApi:getAcVo()
    local acVo = acDresstreeVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          -- if self ~= nil then
          --   self:close()
          -- end
        else
            local canDraw=true
            for i=1,3 do
                local sbIdx=4-i
                self.lbTb[i]:setString(vo["dresstree_a"..sbIdx])
                self.proLbTb[i]:setString(vo["c"..sbIdx].."/"..vo.supportNeed[sbIdx])
                self.fenLbTb[i]:setString(acVo["s"..i])

                if vo["dresstree_a"..sbIdx]>0 then
                    self.btnTb[sbIdx]:setEnabled(true)
                else
                    self.btnTb[sbIdx]:setEnabled(false)
                end
                if vo["c"..sbIdx]<vo.supportNeed[sbIdx] then
                    --未达到要求，装扮
                    canDraw=false
                    tolua.cast(self.btnTb[sbIdx]:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_dresstree_btn1"))
                    
                    self.treesTb[i]:stopAllActions()
                    self.treesTb[i]:initWithSpriteFrameName("acDresstree_tree"..i..".png")
                else
                    self:daDian(sbIdx)
                    if vo.drawTb[sbIdx]==0 then
                        self:playTreeEff(i)
                        self.btnTb[sbIdx]:setEnabled(true)
                        --领取
                        tolua.cast(self.btnTb[sbIdx]:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_anniversary2_btn_get"))
                    else
                        self.treesTb[i]:stopAllActions()
                        self.treesTb[i]:initWithSpriteFrameName("acDresstree_tree"..i..".png")
                        --领取完装扮
                        tolua.cast(self.btnTb[sbIdx]:getChildByTag(11),"CCLabelTTF"):setString(getlocal("ac_dresstree_btn1"))
                    end
                end

                if vo["c"..sbIdx]>0 then
                    self.treesTb[i]:setVisible(true)
                else
                    self.treesTb[i]:setVisible(false)
                end
            end
            self.allBtn:setEnabled(canDraw)
            self:playLightEff(canDraw)
            if canDraw==true then
                self:daDian(4)
            end

            --test---
            -- self:playLightEff(true)
            -- self.treesTb[1]:setVisible(true)
            -- self.treesTb[2]:setVisible(true)
            -- self.treesTb[3]:setVisible(true)
            -- self:playTreeEff(1)
            -- self:playTreeEff(2)
            -- self:playTreeEff(3)
        end
    end
end

function acDresstreeTab1:playTreeEff(idx)
    local sp=self.treesTb[idx]
    sp:initWithSpriteFrameName("acDresstree_tree"..idx..idx..".png")

    local scaleNum=1
    local scaleto = CCScaleTo:create(1,scaleNum-0.1,scaleNum-0.1)
    local scaleBack = CCScaleTo:create(1,scaleNum+0.1,scaleNum+0.1)
    local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
    local repeatRotate = CCRepeatForever:create(seq)
    sp:runAction(repeatRotate)
end

function acDresstreeTab1:playLightEff(isShow)
    for k,v in pairs(self.lightTb) do
        v:setVisible(false)
    end

    local function showFun(idx)
        if idx>3 then
            idx=1
        end
        local lightSp=self.lightTb[idx]
        lightSp:setVisible(true)

        -- local fadeIn=CCFadeIn:create(1)
        -- local fadeOut=CCFadeOut:create(1)
        -- local carray=CCArray:create()
        -- carray:addObject(fadeIn)
        -- carray:addObject(fadeOut)
        -- local seq1 = CCSequence:create(carray)
        -- lightSp:runAction(seq1)

        local function callFuns()
            self.lightTb[idx]:setVisible(false)
            showFun(idx+1)
        end
        local callFunc=CCCallFunc:create(callFuns)
        local delay= CCDelayTime:create(1)
        local carray2=CCArray:create()
        carray2:addObject(delay)
        carray2:addObject(callFunc)
        local seq2 = CCSequence:create(carray2)
        lightSp:runAction(seq2)
    end
    
    if self.isPlaying==false and isShow==true then
        self.isPlaying=true
        showFun(1)
    end
end

function acDresstreeTab1:daDian(type)
    local events={}
    local oneKey=nil
    if type==3 then
        oneKey="ac_shengdanshu_1"
        events={ac_shengdanshu_1={type=1,value=1}}-- 完成圣诞帽区域的人数。
    elseif type==1 then
        oneKey="ac_shengdanshu_2"
        events={ac_shengdanshu_12={type=1,value=1}}--完成圣诞袜区域的人数。
    elseif type==2 then
        oneKey="ac_shengdanshu_3"
        events={ac_shengdanshu_13={type=1,value=1}}-- 完成圣诞环区域的人数.
    elseif type==4 then
        oneKey="ac_shengdanshu_4"
        events={ac_shengdanshu_4={type=1,value=1}}-- 完成整个圣诞树的人数。
    else
        do return end
    end
    G_dadian(events)
end

function acDresstreeTab1:dispose()
    if self.lightTb then
        for k,v in pairs(self.lightTb) do
            v:stopAllActions()
        end
    end
    self.isPlaying=false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
