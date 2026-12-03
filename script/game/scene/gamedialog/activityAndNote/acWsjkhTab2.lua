acWsjkhTab2=commonDialog:new()

function acWsjkhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acWsjkhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end
function acWsjkhTab2:updateUI()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acWsjkhTab2:initTableView()
    local vo=acWsjkhVoApi:getAcVo()
    if vo.appear==2 then
    elseif vo.version == 8 then
        G_addSp_noPlist(self.bgLayer, "public/acWsjkh/acWsjkh_tab2Bkg.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5, 0), childNum=0})
    else
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg = CCSprite:create("public/acWsjkhBkg2.jpg");
        bigBg:setScaleX((G_VisibleSizeWidth-42)/bigBg:getContentSize().width)
        bigBg:setScaleY((G_VisibleSizeHeight-186)/bigBg:getContentSize().height)
        bigBg:ignoreAnchorPointForPosition(false)
        bigBg:setOpacity(150)
        bigBg:setAnchorPoint(ccp(0.5,0.5))
        bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5-68))
        self.bgLayer:addChild(bigBg)
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    end

    local infoBkg = G_addSp_noPlist(self.bgLayer, "public/acWsjkh/acWsjkh_tab2Banner.png", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local acLabel = GetTTFLabel(getlocal("ac_wsjkh_time_lb2"),25)
    acLabel:setAnchorPoint(ccp(0.5,1))
    acLabel:setColor(ccc3(255,180,0))
    acLabel:setPosition(ccp(infoBkg:getContentSize().width*0.5,infoBkg:getContentSize().height-10))
    infoBkg:addChild(acLabel)

    local str11="ac_wsjkh_tab2_desc"
    if vo.appear and vo.appear==2 then
        str11="ac_wsjkh2_tab2_desc"
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(infoBkg:getContentSize().width-20, 80),getlocal(str11),G_getLS(20, 18),kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(10,10))
    infoBkg:addChild(desTv)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

    local acVo = acWsjkhVoApi:getAcVo()
    local timeStr=acWsjkhVoApi:getTimeStr2()
    local messageLabel=GetTTFLabel(getlocal("ac_wsjkh_time_lb2").." "..timeStr,G_getLS(20, 18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_getW(infoBkg)*0.5, G_getH(infoBkg)-90))
    infoBkg:addChild(messageLabel)

    local function infoFun()
        local td=smallDialog:new()
        local tabStr = nil 
        tabStr ={"\n",getlocal("ac_wsjkh_tab2_info3"),"\n",getlocal("ac_wsjkh_tab2_info2"),"\n",getlocal("ac_wsjkh_tab2_info1"),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoFun,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
    menuDesc:setPosition(ccp(infoBkg:getContentSize().width-50,infoBkg:getContentSize().height-15))
    infoBkg:addChild(menuDesc)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-190-185),nil)-- -200
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,30))--40
    self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(120)--120

    if acWsjkhVoApi:canPlay()==false then
        local maskH=G_VisibleSizeHeight-160
        if acVo.version and acVo.version==4 then
            local cellH=800
            if G_isIphone5()==false and G_isIphoneX()==false then
                cellH=620
            end
            maskH=cellH-120
        elseif acVo and acVo.version == 8 then
            maskH=G_VisibleSizeHeight-150
        end

        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
        local rect=CCSizeMake(640,maskH)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setAnchorPoint(ccp(0.5,0))
        touchDialogBg:setOpacity(255)
        touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,0)
        self.bgLayer:addChild(touchDialogBg,20);

        local acLabel = GetTTFLabel(getlocal("acOver"),30)
        acLabel:setAnchorPoint(ccp(0.5,0.5))
        acLabel:setColor(ccc3(255,180,0))
        acLabel:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
        touchDialogBg:addChild(acLabel)
    end
end

function acWsjkhTab2:eventHandler( handler,fn,idx,cel )
  local cellH=800
  if G_isIphone5()==false and G_isIphoneX()==false then
    cellH=600
  end
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,cellH)-- -100
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWsjkhVoApi:getAcVo()
    self:initProgress(cell,cellH)
    if vo.appear==2 then
        self:initPumpkin2(cell,cellH)
    else
        self:initPumpkin(cell,cellH)
    end
    self:initItem(cell,cellH)

    if G_isGermony() then
        -- self:initFBbtn(cell,cellH)
    end

    local function btnClick(tag,object)
      if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        if tag==1 then
            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.wsjkh then
                    acWsjkhVoApi:updata(sData.data.wsjkh) 
                    
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acWsjkhInfoDialog"
                    local td = acWsjkhInfoDialog:new()
                    local titleStr = getlocal("ac_wsjkh_tab2_lab2")
                    local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 380}
                    td:init(params)
                end
            end
            socketHelper:wsjkh_memrank(callFun)
        else
            if vo.itemNumTb[1]<1 and vo.itemNumTb[2]<1 and vo.itemNumTb[3]<1 and vo.itemNumTb[4]<1 then
                do return end
            end
            if acWsjkhVoApi:canPlay()==false then
                do return end
            end
            self:throw(nil)
        end
    end

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,getlocal("ac_wsjkh_tab2_btn1"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-2);
    btn1:setPosition(ccp(G_VisibleSizeWidth*0.25,35))
    self.bgLayer:addChild(btn1)

    local btnStr=getlocal("ac_wsjkh_tab2_btn2")
    if acWsjkhVoApi:canPlay()==false then
        btnStr=getlocal("dailyAnswer_tab1_question_title3")
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,btnStr,25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-2);
    btn2:setPosition(ccp(G_VisibleSizeWidth*0.75,35))
    self.bgLayer:addChild(btn2)

    if vo.itemNumTb[1]<1 and vo.itemNumTb[2]<1 and vo.itemNumTb[3]<1 and vo.itemNumTb[4]<1 then
        btnItem2:setEnabled(false)
    elseif acWsjkhVoApi:canPlay()==false then
        btnItem2:setEnabled(false)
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

function acWsjkhTab2:initPumpkin(cell,cellH)
    local sy=cellH-500
    if G_isIphone5()==false and G_isIphoneX()==false then
        sy=sy+90
    end
    local bkg3 = CCSprite:createWithSpriteFrameName("acWsjkh_img3.png")
    bkg3:setAnchorPoint(ccp(0.5, 0))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
    -- bkg3:setOpacity(0)
    cell:addChild(bkg3)
    self.bkg3=bkg3

    -- local bkg_def = CCSprite:createWithSpriteFrameName("acWsjkh_img3.png")
    -- bkg_def:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg_def:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    -- bkg3:addChild(bkg_def)
    -- self:flash(bkg_def)

    -- local bkg1 = CCSprite:createWithSpriteFrameName("acWsjkh_img1.png")
    -- bkg1:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg1:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    -- bkg3:addChild(bkg1,10)

    -- local bkg2 = CCSprite:createWithSpriteFrameName("acWsjkh_img2.png")
    -- bkg2:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg2:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    -- bkg3:addChild(bkg2)

    local bkg1 = G_addSp(bkg3, getCenterPoint(bkg3), "acWsjkh_light.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.8})
    local bkg2 = G_addSp(bkg3, ccp(G_getW(bkg3)/2+10, G_getH(bkg3)/2), "acWsjkh_pumpkin.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=1})

    local bkg4 = CCSprite:createWithSpriteFrameName("acWsjkh_flashImg.png")
    bkg4:setAnchorPoint(ccp(0.5, 0.5))
    bkg4:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    bkg3:addChild(bkg4,11)
    bkg4:setVisible(false)
    self.flashImg=bkg4

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    bkg4:setBlendFunc(blendFunc)

    local p1 = CCParticleSystemQuad:create("public/ui.plist")
    p1:setPositionType(kCCPositionTypeGrouped)
    p1:setAnchorPoint(ccp(0.5,0.5))
    p1:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.25))
    -- p1:setAutoRemoveOnFinish(true) -- 自动移除
    p1:setScale(1.5)
    bkg3:addChild(p1,20)

    local delayTime = CCDelayTime:create(0.1)
    local fadeOut=CCTintTo:create(0.5,80,80,80)
    local fadeIn=CCTintTo:create(0.5,255,255,255)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    bkg4:runAction(CCRepeatForever:create(seq))

    local img1 = CCSprite:createWithSpriteFrameName("acWsjkh_s1.png")
    img1:setAnchorPoint(ccp(0.5, 0.5))
    img1:setPosition(ccp(203.5, 106.5))
    bkg3:addChild(img1)

    local img2 = CCSprite:createWithSpriteFrameName("acWsjkh_s2.png")
    img2:setAnchorPoint(ccp(0.5, 0.5))
    img2:setPosition(ccp(201, 122))
    bkg3:addChild(img2)

    local img3 = CCSprite:createWithSpriteFrameName("acWsjkh_s3.png")
    img3:setAnchorPoint(ccp(0.5, 0.5))
    img3:setPosition(ccp(201, 136.5))
    bkg3:addChild(img3)

    local img4 = CCSprite:createWithSpriteFrameName("acWsjkh_s4.png")
    img4:setAnchorPoint(ccp(0.5, 0.5))
    img4:setPosition(ccp(201, 145.5))
    bkg3:addChild(img4)

    local img5 = CCSprite:createWithSpriteFrameName("acWsjkh_s5.png")
    img5:setAnchorPoint(ccp(0.5, 0.5))
    img5:setPosition(ccp(201, 161.5))
    bkg3:addChild(img5)

    img1:setVisible(false)
    img2:setVisible(false)
    img3:setVisible(false)
    img4:setVisible(false)
    img5:setVisible(false)
    local vo=acWsjkhVoApi:getAcVo()
    if vo.curNum>=vo.boxNumTb[1] then
        img1:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[2] then
        img2:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[3] then
        img3:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[4] then
        img4:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[5] then
        img5:setVisible(true)
    end
end

function acWsjkhTab2:initPumpkin2(cell,cellH)
    local sy=cellH-450
    if G_isIphone5()==false and G_isIphoneX()==false then
        sy=sy+110
    end
    local bkg3 = CCSprite:createWithSpriteFrameName("acWsjkh2_bkg.png")
    bkg3:setAnchorPoint(ccp(0.5, 0))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,sy))
    bkg3:setOpacity(0)
    cell:addChild(bkg3)
    self.bkg3=bkg3

    -- local bkg_def = CCSprite:createWithSpriteFrameName("acWsjkh_img3.png")
    -- bkg_def:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg_def:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    -- bkg3:addChild(bkg_def)
    -- self:flash(bkg_def)

    local bkg1 = CCSprite:createWithSpriteFrameName("acWsjkh2_bkg.png")
    bkg1:setAnchorPoint(ccp(0.5, 0.5))
    bkg1:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    bkg3:addChild(bkg1,2)

    local bkg2 = CCSprite:createWithSpriteFrameName("acWsjkh2_bkg2.png")
    bkg2:setAnchorPoint(ccp(0.5, 0.5))
    bkg2:setPosition(ccp(135,145))
    -- bkg3:addChild(bkg2)

    local bkg4 = CCSprite:createWithSpriteFrameName("acWsjkh2_light.png")
    bkg4:setAnchorPoint(ccp(0.5, 0.5))
    bkg4:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    bkg3:addChild(bkg4,21)
    bkg4:addChild(bkg2)
    bkg4:setVisible(false)
    bkg4:setOpacity(0)
    self.flashImg=bkg4

    local bkg5 = CCSprite:createWithSpriteFrameName("acWsjkh2_light.png")
    bkg5:setAnchorPoint(ccp(0.5, 0.5))
    bkg5:setScale(4)
    bkg5:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.5))
    bkg3:addChild(bkg5)

    local bkg6 = CCSprite:createWithSpriteFrameName("acWsjkh2_bkg3.png")
    bkg6:setAnchorPoint(ccp(0,1))
    -- bkg6:setScale(4)
    bkg6:setPosition(ccp(54,255))
    bkg3:addChild(bkg6,33)

    local bkg8 = CCSprite:createWithSpriteFrameName("acWsjkh2_light2.png")
    bkg8:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg8:setScale(2)
    bkg8:setPosition(ccp(242.5, 123.5))
    bkg3:addChild(bkg8)

    local bkg9 = CCSprite:createWithSpriteFrameName("acWsjkh2_light2.png")
    bkg9:setAnchorPoint(ccp(0.5, 0.5))
    -- bkg9:setScale(2)
    bkg9:setOpacity(0)
    bkg9:setPosition(ccp(242.5, 123.5))
    bkg3:addChild(bkg9)

    self:addEff(bkg8,bkg9)

    local p1 = CCParticleSystemQuad:create("public/ui.plist")
    p1:setPositionType(kCCPositionTypeGrouped)
    p1:setAnchorPoint(ccp(0.5,0.5))
    p1:setPosition(ccp(bkg3:getContentSize().width*0.5,bkg3:getContentSize().height*0.25))
    -- p1:setAutoRemoveOnFinish(true) -- 自动移除
    p1:setScale(1.5)
    bkg3:addChild(p1,32)

    local delayTime = CCDelayTime:create(0.1)
    local fadeOut=CCTintTo:create(0.5,80,80,80)
    local fadeIn=CCTintTo:create(0.5,255,255,255)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    bkg4:runAction(CCRepeatForever:create(seq))

    local img1 = CCSprite:createWithSpriteFrameName("acWsjkh2_t1.png")
    img1:setAnchorPoint(ccp(0.5, 0.5))
    img1:setPosition(ccp(239, 70))
    bkg3:addChild(img1)

    local img2 = CCSprite:createWithSpriteFrameName("acWsjkh2_t2.png")
    img2:setAnchorPoint(ccp(0.5, 0.5))
    img2:setPosition(ccp(239.5, 83))
    bkg3:addChild(img2)

    local img3 = CCSprite:createWithSpriteFrameName("acWsjkh2_t3.png")
    img3:setAnchorPoint(ccp(0.5, 0.5))
    img3:setPosition(ccp(239.5, 104))
    bkg3:addChild(img3)

    local img4 = CCSprite:createWithSpriteFrameName("acWsjkh2_t4.png")
    img4:setAnchorPoint(ccp(0.5, 0.5))
    img4:setPosition(ccp(240.5, 118.5))
    bkg3:addChild(img4)

    local img5 = CCSprite:createWithSpriteFrameName("acWsjkh2_t5.png")
    img5:setAnchorPoint(ccp(0.5, 0.5))
    img5:setPosition(ccp(239.5, 127))
    bkg3:addChild(img5)

    img1:setVisible(false)
    img2:setVisible(false)
    img3:setVisible(false)
    img4:setVisible(false)
    img5:setVisible(false)
    bkg6:setVisible(false)
    local vo=acWsjkhVoApi:getAcVo()
    if vo.curNum>=vo.boxNumTb[1] then
        img1:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[2] then
        img2:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[3] then
        img3:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[4] then
        img4:setVisible(true)
    end
    if vo.curNum>=vo.boxNumTb[5] then
        img5:setVisible(true)
        bkg6:setVisible(true)
    end
end

function acWsjkhTab2:addEff(img,img2)
    local function playEndCallback()
        self:addEff(img2,img)
    end
    local timeNum=3
    img:setScale(0.6)
    img:setOpacity(255)
    local scaleTo = CCScaleTo:create(timeNum,3)
    local rotateBy = CCRotateBy:create(timeNum,60)
    local fadeOut=CCFadeOut:create(timeNum)

    local carray1=CCArray:create()
    carray1:addObject(scaleTo)
    carray1:addObject(rotateBy)
    carray1:addObject(fadeOut)
    local spawn1=CCSpawn:create(carray1)
    local acArr11=CCArray:create()
    acArr11:addObject(spawn1)
    local seq11=CCSequence:create(acArr11)
    img:runAction(seq11)


    local delayTime = CCDelayTime:create(timeNum*0.5)
    local callFunc=CCCallFuncN:create(playEndCallback)

    local carray2=CCArray:create()
    carray2:addObject(delayTime)
    carray2:addObject(callFunc)
    local seq22=CCSequence:create(carray2)
    img:runAction(seq22)
end

function acWsjkhTab2:initFBbtn(cell,cellH)
    local function feedClkHandler(tag,object)
        local function sendFeedCallback()
            local function realSwitchSubTab(fn,data)
                local ret2,sData2=base:checkServerData(data)
                if ret2==true and sData2.data then
                    acWsjkhVoApi:updata(sData2.data.wsjkh)
                    FormatItem2(sData2.data.reward,true,true)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
                    self:updateUI()
                end
            end
            if self.isFeed==0 then
                --请求第一次分享奖励
                socketHelper:wsjkh_fbreward(realSwitchSubTab)
            end            
        end
        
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
                    local vo=acWsjkhVoApi:getAcVo()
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
        --请求是否分享和url
        socketHelper:wsjkh_fbURL(feedFun)
    end
    local btnSy=cellH*0.5
    local feedBtn=GetButtonItem("acBeerDay_fbBtn1.png","acBeerDay_fbBtn2.png","acBeerDay_fbBtn2.png",feedClkHandler)
    feedBtn:setAnchorPoint(ccp(0,0))
    local feedMenu=CCMenu:createWithItem(feedBtn)
    feedMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    feedMenu:setPosition(ccp(50, btnSy))
    cell:addChild(feedMenu)

    local feedBtnLb=GetTTFLabelWrap(getlocal("ac_beerfestival_lab11"),22,CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    feedBtnLb:setAnchorPoint(ccp(0.5,1))
    feedBtnLb:setPosition(ccp(96,btnSy))
    cell:addChild(feedBtnLb)
end

function acWsjkhTab2:initItem(cell,cellH)
    local vo=acWsjkhVoApi:getAcVo()
    local function showFun(hd,fn,idx)
        if acWsjkhVoApi:canPlay()==false then
            do return end
        end
        local function throwCallFun(num,closeFun)
            self:throw(idx,num,closeFun)
        end

        require "luascript/script/game/scene/gamedialog/activityAndNote/acWsjkhThrowDialog"
        local td = acWsjkhThrowDialog:new(idx,throwCallFun)
        local titleStr = getlocal("ac_wsjkh_tab2_lab3")
        local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 470, noTouch=true}
        td:init(params)

    end
    local addx = 0
    local sy = 220
    local iconW = 100
    local iconInterval = 10
    if G_isIphone5()==false and G_isIphoneX()==false then
        sy = 160
        iconW = 80
        addx = 30
    end

    if vo and vo.version == 8 then
        iconW = 100
        iconInterval = 55
        addX = (G_SW - 4*iconW - 3*iconInterval)/2
    end
    self.spTb={}
    for i=1,4 do --对应四种种子的各种信息
        local sx = addx+iconW+10+(iconW+50)*(i-1)
        if vo and vo.version == 8 then
            sx = addX+iconW/2+(i-1)*(iconW+iconInterval)
        end
        local middlepic = nil
        if  i ==4 then
            middlepic ="iconBg_orange.png"
        elseif  i ==3 then
            middlepic ="iconBg_purple.png"
        elseif  i ==2 then
            middlepic ="iconBg_blue.png"
        elseif  i ==1 then
            middlepic ="iconBg_green.png"
        else
            middlepic = "iconBg_blue.png"
        end

        local downPic = LuaCCSprite:createWithSpriteFrameName(middlepic,showFun)
        downPic:setAnchorPoint(ccp(0.5,0))
        downPic:setTouchPriority(-(self.layerNum-1)*20-2)
        downPic:setPosition(ccp(sx,sy))
        downPic:setTag(i)
        cell:addChild(downPic)

        local item=FormatItem(vo.itemTb[i])[1]
        local iconPicShow = LuaCCSprite:createWithSpriteFrameName(item.pic,showFun)
        -- iconPicShow:setTouchPriority(-(self.layerNum-1)*20-2)
        iconPicShow:setAnchorPoint(ccp(0.5,0.5))
        iconPicShow:setPosition(getCenterPoint(downPic))
        -- iconPicShow:setTag(i)
        downPic:addChild(iconPicShow)

        local seed = GetTTFLabelWrap(item.name,18,CCSizeMake(downPic:getContentSize().width+4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        seed:setAnchorPoint(ccp(0.5,0.5))
        seed:setPosition(ccp(sx,sy-15))
        cell:addChild(seed,1)

        local seedNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("acWsjkh_numBg.png",CCRect(5, 8, 1, 8),function()end)
        seedNumBg:setContentSize(CCSizeMake(iconW,30))
        seedNumBg:ignoreAnchorPointForPosition(false)
        seedNumBg:setAnchorPoint(ccp(0.5,0.5))
        seedNumBg:setPosition(ccp(sx,seed:getPositionY()-30))
        cell:addChild(seedNumBg,1)

        local seedNumStr = GetTTFLabelWrap(vo.itemNumTb[i],22,CCSizeMake(downPic:getContentSize().width+4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        seedNumStr:setAnchorPoint(ccp(0.5,0.5))
        seedNumStr:setColor(ccc3(iconW,255,0))
        seedNumStr:setPosition(ccp(sx,seed:getPositionY()-30))
        cell:addChild(seedNumStr,2)


        self.spTb[i]=ccp(sx,sy+iconW*0.5)
    end
    self.cell=cell
end

function acWsjkhTab2:initProgress(cell,cellH)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
    local posY=cellH-60
    if G_isIphone5()==false and G_isIphoneX()==false then
        posY=posY+10
    end
    local barWidth=450
    local vo=acWsjkhVoApi:getAcVo()
    local needLuck=vo.boxNumTb
    local centerWidth=(G_VisibleSizeWidth-60)/2
    local acPoint=vo.curNum

    local percentStr=""
    local totalNum = needLuck[SizeOfTable(needLuck)]
    local per=acPoint/totalNum*100
    AddProgramTimer(cell,ccp(centerWidth+15,posY),11,12,percentStr,"acWsjkh_tab2_proBg.png","acWsjkh_tab2_pro.png",13,1,1)
    local timerSpriteLv=cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local timerSpriteBg=cell:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local totalWidth=timerSpriteBg:getContentSize().width
    local totalHeight=timerSpriteBg:getContentSize().height

    -- local startBkg=CCSprite:createWithSpriteFrameName("openYear_progress_cur_bkg.png")
    -- startBkg:setScale(1.2)
    -- cell:addChild(startBkg,2)
    -- startBkg:setPosition(60,posY)

    local curNumLab=GetTTFLabel(getlocal("ac_wsjkh_tab2_lab1",{acPoint}),G_getLS(20, 18))
    curNumLab:setAnchorPoint(ccp(0,0.5))
    curNumLab:setColor(G_ColorYellow)
    curNumLab:setPosition(30,posY-80)
    cell:addChild(curNumLab,2)

    -- local function nilFunc(index)
    --     if vo.boxStateTb[index]
    -- end
    -- 每一段进度值
    for k,v in pairs(needLuck) do
        local sx = v/totalNum*totalWidth
        local keDuLb=GetTTFLabel(v,22)
        keDuLb:setAnchorPoint(ccp(0.5,1))
        keDuLb:setPosition(sx,-10)
        timerSpriteLv:addChild(keDuLb)

        local flag=vo.boxStateTb[k]
        local function clickBoxHandler(tag,object)  
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local state=vo.boxStateTb[tag] or 1
            if state==0 and vo.curNum>=vo.boxNumTb[tag] then
                local function callFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.wsjkh then
                        acWsjkhVoApi:updata(sData.data.wsjkh) 
                        FormatItem2(sData.data.reward,true,true)
                        self:updateUI()
                    end
                end
                socketHelper:wsjkh_scoreReward(tag,callFun)
            else
                local reward={vo.boxRewardTb[tag].gift}
                local titleStr=getlocal("activity_openyear_baoxiang" .. k)
                local desStr=getlocal("activity_openyear_allreward_des")
                -- activity_openyear_baoxiang1
                -- local titleColor
                -- if k==1 then
                --     titleColor=G_ColorWhite
                -- elseif k==2 then
                --     titleColor=G_ColorGreen
                -- elseif k==3 then
                --     titleColor=G_ColorBlue
                -- elseif k==4 then
                --     titleColor=G_ColorPurple
                -- elseif k==5 then
                --     titleColor=G_ColorOrange
                -- end
                -- require "luascript/script/game/gamemodel/activity/acOpenyearVoApi"
                -- acOpenyearVoApi:showRewardKu(titleStr,self.layerNum,reward,desStr,titleColor)


                -- G_showReward_new(self.layerNum+1, CCSizeMake(540, 450), nil, nil, {}, {vo.boxRewardTb[tag].gift}, titleStr)
                local btnStr = getlocal("confirm")
                local btnTb = {}
                btnTb.handler = function()end
                btnTb.name = btnStr
                G_showRewardSmallDialog2(self.layerNum+1,FormatItem(vo.boxRewardTb[tag].gift, nil, true),{btnTb},titleStr,nil,desStr,350,{armyUniformFlag = 0,showNum=true,cellHeight=130})
            end
        end

        local boxSpStr="daily_active_box_"..k..".png"
        local boxSp=GetButtonItem(boxSpStr,boxSpStr,boxSpStr,clickBoxHandler,k,nil,0)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        local boxBtn=CCMenu:createWithItem(boxSp)
        boxBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        boxBtn:setPosition(ccp(sx,12))
        timerSpriteLv:addChild(boxBtn,2)
        boxSp:setScale(0.8)

      -- local boxSp=LuaCCSprite:createWithSpriteFrameName("acWsjkh_box.png",clickBoxHandler)
      -- boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
      -- boxSp:setPosition(sx,12)
      -- timerSpriteLv:addChild(boxSp,3)
      -- if k~=SizeOfTable(needLuck) then
      --   boxSp:setScale(0.8)
      -- end

      local canDraw= flag==0 and acPoint>=v
      if flag==1 then
        boxSp:setEnabled(false)
      elseif canDraw==true then
        -- local lightEff = CCParticleSystemQuad:create("public/btnParticle/lotteryLightParticle.plist")
        --     lightEff:setPositionType(kCCPositionTypeGrouped)
        --     lightEff:setPosition(ccp(sx,totalHeight+45))
        --     lightEff:setScale(1)
        --     timerSpriteLv:addChild(lightEff)

        local lightSp = CCSprite:createWithSpriteFrameName("acWsjkh_box_bkg.png")
          lightSp:setPosition(sx,boxBtn:getPositionY())
          lightSp:setAnchorPoint(ccp(0.5,0.5))
          lightSp:setScale(0.8)
          timerSpriteLv:addChild(lightSp)
          -- if k~=SizeOfTable(needLuck) then
          --   lightSp:setScale(0.8)
          -- end

            local time = 0.5--0.07
            local rotate1=CCRotateTo:create(time, 180)
            local rotate2=CCRotateTo:create(time, 360)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            lightSp:runAction(repeatForever)
          elseif flag==3 then
            local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("openYear_box_draw_bkg.png",CCRect(20, 20, 1, 1),function ()end)
            lbBg:setPosition(sx,totalHeight+45)
            timerSpriteLv:addChild(lbBg,4)
            lbBg:setScale(1.2)

            local gsize = 20
          if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
              gsize = 16
              end
              if G_getCurChoseLanguage()=="in" then
                  gsize = 13
              end

            local hasRewardLb=GetTTFLabel(getlocal("activity_hadReward"),gsize)
        hasRewardLb:setPosition(sx,totalHeight+45)
        timerSpriteLv:addChild(hasRewardLb,5)
      end
      
    end

    if playerVoApi:getPlayerAid()==0 then
        local function tfun()
        end
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun);
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
        local rect=CCSizeMake(590,100)
        touchDialogBg:setAnchorPoint(ccp(0,0.5))
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(255)
        touchDialogBg:setPosition(25,posY)
        cell:addChild(touchDialogBg,20);

        local curNumLab=GetTTFLabelWrap(getlocal("ac_wsjkh_tab2_lab9"),G_getLS(25,18),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        curNumLab:setAnchorPoint(ccp(0.5,0.5))
        curNumLab:setPosition(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5)
        touchDialogBg:addChild(curNumLab)
    end
end

function acWsjkhTab2:throw(idx,num,closeFun)
    local num1,num2,num3,num4
    local vo=acWsjkhVoApi:getAcVo()
    if idx==nil then
        num1=vo.itemNumTb[1]
        num2=vo.itemNumTb[2]
        num3=vo.itemNumTb[3]
        num4=vo.itemNumTb[4]
    else
        if idx==1 then
            num1=num
        elseif idx==2 then
            num2=num
        elseif idx==3 then
            num3=num
        elseif idx==4 then
            num4=num
        end
    end

    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wsjkh then
            if closeFun then
                closeFun()
            end
            acWsjkhVoApi:updata(sData.data.wsjkh) 
            local function showFun()
                self:flash2(sData.data.reward)
            end
            if idx==nil then
                local numTb={num1,num2,num3,num4}
                for i=1,4 do
                    local isShow=false
                    print(numTb[i])
                    if numTb[i]>0 then
                        if isShow==false then
                            isShow=true
                            self:showEff(i,showFun)
                        else
                            self:showEff(i)
                        end
                    end
                end
            else
                self:showEff(idx,showFun)
            end
        end
    end
    local function buyCall()
        socketHelper:wsjkh_fill(num1,num2,num3,num4,callFun)
    end
    if playerVoApi:getPlayerAid()==0 then
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyCall,getlocal("dialog_title_prompt"),getlocal("ac_wsjkh_tab2_lab8"),nil,self.layerNum+2)
    else
        buyCall()
    end
end

function acWsjkhTab2:showEff(idx,callFun)
    local vo=acWsjkhVoApi:getAcVo()
    local startP=self.spTb[idx]
    local targetP=ccp(self.bkg3:getPositionX(),self.bkg3:getPositionY()+self.bkg3:getContentSize().height*0.5)
    local endP=ccp(targetP.x-startP.x,targetP.y-startP.y)

    local function endFun()
        if rewardSp then
            rewardSp:stopAllActions()
            rewardSp:removeFromParentAndCleanup(true)
            rewardSp=nil
        end
        if callFun then
            callFun()
        end
    end

    --create
    local item=FormatItem(vo.itemTb[idx])[1]
    local rewardSp = LuaCCSprite:createWithSpriteFrameName(item.pic,function()end)
    rewardSp:setAnchorPoint(ccp(0.5,0.5))
    rewardSp:setPosition(startP)
    self.cell:addChild(rewardSp)

    --rotation
    local time = 1
    local rotate1=CCRotateTo:create(time, 180)
    local rotate2=CCRotateTo:create(time, 360)
    local acArr=CCArray:create()
    acArr:addObject(rotate1)
    acArr:addObject(rotate2)
    local seq=CCSequence:create(acArr)
    local repeatForever=CCRepeatForever:create(seq)
    rewardSp:runAction(repeatForever)

    --move
    local move1=CCMoveBy:create(time,endP)
    local acArr2=CCArray:create()
    acArr2:addObject(move1)
    local seq2=CCSequence:create(acArr2)
    rewardSp:runAction(seq2)

    --scale
    local ccScaleTo = CCScaleTo:create(time,0)
    -- local delay=CCDelayTime:create(time)
    local callFunc=CCCallFunc:create(endFun)
    local acArr3=CCArray:create()
    acArr3:addObject(ccScaleTo)
    -- acArr3:addObject(delay)
    acArr3:addObject(callFunc)
    local seq3=CCSequence:create(acArr3)
    rewardSp:runAction(seq3)
end

function acWsjkhTab2:flash(sp)
    local fadeOut=CCTintTo:create(1,80,80,80)
    local fadeIn=CCTintTo:create(1,255,255,255)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    sp:runAction(CCRepeatForever:create(seq))
end

function acWsjkhTab2:flash2(reward)
    self.flashImg:setVisible(true)
    local fadeOut=CCTintTo:create(0.5,0,0,0)
    local fadeIn=CCTintTo:create(0.5,255,255,255)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    self.flashImg:runAction(seq)

    local function callFun()
        self.flashImg:setVisible(false)
        FormatItem2(reward,true,true)
        self:updateUI()
    end
    local acDelay = CCDelayTime:create(0.5)
    local acCallFunc = CCCallFunc:create(callFun)
    local acArr=CCArray:create()
    acArr:addObject(acDelay)
    acArr:addObject(acCallFunc)
    local seq2=CCSequence:create(acArr)
    self.flashImg:runAction(seq2)
end

function acWsjkhTab2:dispose()
    local vo=acWsjkhVoApi:getAcVo()
    if vo and vo.version == 8 then
        G_rj("public/acWsjkh/acWsjkh_tab2Bkg.jpg")
    end
    G_rj("public/acWsjkh/acWsjkh_tab2Banner.png")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
