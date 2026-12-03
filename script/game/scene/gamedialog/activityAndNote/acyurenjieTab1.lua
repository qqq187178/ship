acyurenjieTab1 ={}
function acyurenjieTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acyurenjieTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acyurenjieVoApi:getAcVo()
    self.cfg=foolday2018Cfg["cfg"..vo.cfg]
    self.effTb={false,false,false}
    self:initTableView()
    return self.bgLayer
end

function acyurenjieTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg=CCSprite:create("public/acGhost_bkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setScaleY((G_VisibleSizeHeight-190)/upBg:getContentSize().height)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160))
    self.bgLayer:addChild(upBg)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22))
    endLab:setAnchorPoint(ccp(0.5,0.5))
    endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(endLab)

    self:initTitle()
    self:initBtn()
    self:initAward()
    self:updateUI()
end

function acyurenjieTab1:initAward()
    local vo=acyurenjieVoApi:getAcVo()
    local sy=G_VisibleSizeHeight-320
    local sx=80

    local awardLb=GetTTFLabel(getlocal("ac_yurenjie_lab2"),G_getLS(20,16))
    awardLb:setAnchorPoint(ccp(0.5,0))
    awardLb:setColor(ccc3(75,226,125))
    awardLb:setPosition(ccp(G_VisibleSizeWidth-sx-20,sy))
    self.bgLayer:addChild(awardLb)

    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_yrj_bkg2.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(120,35))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(awardLb:getPositionX(),awardLb:getPositionY()-10))
    self.bgLayer:addChild(backSprie)

    local jfLb=GetTTFLabel(vo.jifen,20)
    jfLb:setAnchorPoint(ccp(0.5,0.5))
    jfLb:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height*0.5))
    backSprie:addChild(jfLb)
    self.jfLb=jfLb

    local awardLb2=GetTTFLabelWrap(getlocal("ac_yurenjie_lab3"),G_getLS(20,18),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardLb2:setAnchorPoint(ccp(0.5,1))
    awardLb2:setPosition(ccp(sx+100,sy-50))
    self.bgLayer:addChild(awardLb2)

    local function bigRewardFun(a1,a2,tag)
        local award=self.cfg.gift[4]
        local titleStr=getlocal("ac_yurenjie_lab15")
        G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr,"")
    end
    local totalBtn = LuaCCSprite:createWithSpriteFrameName("ac_yrj_box2.png",bigRewardFun)
    -- totalBtn:setScale(80/totalBtn:getContentSize().width)
    totalBtn:setAnchorPoint(ccp(0.5,1))
    totalBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    totalBtn:setPosition(ccp(sx+100,sy+20))
    self.bgLayer:addChild(totalBtn)

    local awardLb3=GetTTFLabelWrap(getlocal("ac_jjhd_award"),G_getLS(20,18),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardLb3:setAnchorPoint(ccp(0.5,1))
    awardLb3:setPosition(ccp(sx,sy-50))
    self.bgLayer:addChild(awardLb3)

    local function allRewardFun(a1,a2,tag)
        local award1=self.cfg.gift[1]
        local award2=self.cfg.gift[2]
        local award3=self.cfg.gift[3]
        local titleStr1=getlocal("ac_yurenjie_lab6")
        local titleStr2=getlocal("ac_yurenjie_lab8")
        local titleStr3=getlocal("ac_yurenjie_lab7")
        G_showReward2(award1,self.layerNum+1,CCSizeMake(600,650),true,titleStr1,"",getlocal("confirm"),nil,titleStr2,award2,titleStr3,award3)
    end
    local allBtn = LuaCCSprite:createWithSpriteFrameName("ac_yrj_box1.png",allRewardFun)
    allBtn:setScale(0.8)
    allBtn:setAnchorPoint(ccp(0.5,1))
    allBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    allBtn:setPosition(ccp(sx,sy+5))
    self.bgLayer:addChild(allBtn)
end

function acyurenjieTab1:initTitle()
    local titleW = G_VisibleSizeWidth-40
    local titleH = 130
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_yrj_descBkg.png",CCRect(1, 1, 8, 117),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    local vo = acyurenjieVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt-24*3600)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_yurenjie_tab1_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_yurenjie_tab1_info6",self.cfg.point),"\n",getlocal("ac_yurenjie_tab1_info5"),"\n",getlocal("ac_yurenjie_tab1_info4"),"\n",getlocal("ac_yurenjie_tab1_info3"),"\n",getlocal("ac_yurenjie_tab1_info2"),"\n",getlocal("ac_yurenjie_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self.cellH2=150

    local function callBack2(...)
        return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(G_VisibleSizeWidth,self.cellH2),nil)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,35))
    self.bgLayer:addChild(self.tv2,3)

    local xcSp = LuaCCSprite:createWithSpriteFrameName("ac_yrj_bkg.png",function()end)
    self.bgLayer:addChild(xcSp)

    if G_isIphone5()==false and G_isIphoneX() == false then
        xcSp:setAnchorPoint(ccp(0.5,0))
        xcSp:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    else
        xcSp:setAnchorPoint(ccp(0.5,1))
        xcSp:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-350))
    end

    local xcSpH=xcSp:getContentSize().height
    local arrSp1 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_arrow.png",function()end)
    arrSp1:setAnchorPoint(ccp(0,1))
    arrSp1:setPosition(ccp(0,xcSpH-260))
    xcSp:addChild(arrSp1,30)

    local arrSp2 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_arrow.png",function()end)
    arrSp2:setAnchorPoint(ccp(0,1))
    arrSp2:setPosition(ccp(0,xcSpH-120))
    xcSp:addChild(arrSp2,30)

    local arrSp3 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_arrow.png",function()end)
    arrSp3:setAnchorPoint(ccp(0,1))
    arrSp3:setPosition(ccp(0,xcSpH-320))
    xcSp:addChild(arrSp3,30)

    local arrLb1=GetTTFLabel("",22)
    arrLb1:setAnchorPoint(ccp(0,0.5))
    arrLb1:setPosition(ccp(10,18))
    arrSp1:addChild(arrLb1)
    self.arrLb1=arrLb1

    local arrLb11=GetTTFLabel("",22)
    arrLb11:setAnchorPoint(ccp(0,0.5))
    arrLb11:setPosition(ccp(10,-18))
    arrSp1:addChild(arrLb11)
    self.arrLb11=arrLb11

    local arrLb2=GetTTFLabel("",22)
    arrLb2:setAnchorPoint(ccp(0,0.5))
    arrLb2:setPosition(ccp(10,18))
    arrSp2:addChild(arrLb2)
    self.arrLb2=arrLb2

    local arrLb22=GetTTFLabel("",22)
    arrLb22:setAnchorPoint(ccp(0,0.5))
    arrLb22:setPosition(ccp(10,-18))
    arrSp2:addChild(arrLb22)
    self.arrLb22=arrLb22

    local arrLb3=GetTTFLabel("",22)
    arrLb3:setAnchorPoint(ccp(0,0.5))
    arrLb3:setPosition(ccp(10,18))
    arrSp3:addChild(arrLb3)
    self.arrLb3=arrLb3

    local arrLb33=GetTTFLabel("",22)
    arrLb33:setAnchorPoint(ccp(0,0.5))
    arrLb33:setPosition(ccp(10,-18))
    arrSp3:addChild(arrLb33)
    self.arrLb33=arrLb33

    local function drawFun(tag)
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local acData=sData.data.foolday2018
                if acData then
                    acyurenjieVoApi:updata(acData)
                    FormatItem2(self.cfg.gift[tag],true,true)
                end
                self:updateUI()
            end
        end
        socketHelper:foolday2018_donateReward("foolday_a"..tag,getRawardCallback)
    end

    local function drawFun1()
        local fen1_cur=vo.itemPoint and vo.itemPoint.foolday_a1 or 0
        local fen1_max=self.cfg.supportNeed[1]
        print("111",fen1_cur,fen1_max,vo.draw_a1)
        if fen1_cur>=fen1_max and vo.draw_a1==false then
            drawFun(1)
        end
    end
    local xcSp1 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img1.png",function()end)
    xcSp1:setAnchorPoint(ccp(0.5,0.5))
    xcSp1:setPosition(ccp(302.5, 397))
    xcSp:addChild(xcSp1,2)

    local xcSpl1 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img_l1.png",drawFun1)
    xcSpl1:setAnchorPoint(ccp(0.5,0.5))
    xcSpl1:setTouchPriority(-(self.layerNum-1)*20-4)
    xcSpl1:setPosition(ccp(301, 395.5))
    xcSp:addChild(xcSpl1,2)
    self.xcSp1=xcSpl1

    local function drawFun2()
        local fen2_cur=vo.itemPoint and vo.itemPoint.foolday_a2 or 0
        local fen2_max=self.cfg.supportNeed[2]
        print("222",fen2_cur,fen2_max,vo.draw_a2)
        if fen2_cur>=fen2_max and vo.draw_a2==false then
            drawFun(2)
        end
    end
    local xcSp2 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img2.png",function()end)
    xcSp2:setAnchorPoint(ccp(0.5,0.5))
    xcSp2:setPosition(ccp(300.5, 515))
    xcSp:addChild(xcSp2,2)

    local xcSpl2 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img_l2.png",drawFun2)
    xcSpl2:setAnchorPoint(ccp(0.5,0.5))
    xcSpl2:setTouchPriority(-(self.layerNum-1)*20-3)
    xcSpl2:setPosition(ccp(300.5, 517))
    xcSp:addChild(xcSpl2,2)
    self.xcSp2=xcSpl2

    local function drawFun3()
        local fen3_cur=vo.itemPoint and vo.itemPoint.foolday_a3 or 0
        local fen3_max=self.cfg.supportNeed[3]
        print("333",fen3_cur,fen3_max,vo.draw_a3)
        if fen3_cur>=fen3_max and vo.draw_a3==false then
            drawFun(3)
        end
    end
    local xcSp3 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img3.png",function()end)
    xcSp3:setAnchorPoint(ccp(0.5,0.5))
    xcSp3:setPosition(ccp(298.5, 399.5))
    xcSp:addChild(xcSp3,2)

    local xcSpl3 = LuaCCSprite:createWithSpriteFrameName("ac_yrj_img_l3.png",drawFun3)
    xcSpl3:setAnchorPoint(ccp(0.5,0.5))
    xcSpl3:setTouchPriority(-(self.layerNum-1)*20-3)
    xcSpl3:setPosition(ccp(300.5, 415))
    xcSp:addChild(xcSpl3,2)
    self.xcSp3=xcSpl3
end

function acyurenjieTab1:initBtn()
    local vo=acyurenjieVoApi:getAcVo()

    local function btnClick(object,name,tag)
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
                local acData=sData.data.foolday2018
                if acData then
                    local rd=G_clone(acData.reward)
                    if tag<4 then
                        local hasN=self.cfg.point[tag]*vo["curNum_a"..tag]
                        rd.foolday={{foolday_a4=hasN,index=1}}
                        if acData.reward then
                            FormatItem2(rd,true,true)
                        end
                    else
                        self:daDian(3)
                        FormatItem2(self.cfg.gift[4],true,true)
                    end
                    
                    acyurenjieVoApi:updata(acData)
                    -- if acData.poolKey then
                    --     local rdTb={}
                    --     for k,v in pairs(acData.poolKey) do
                    --         table.insert(rdTb,FormatItem(self.cfg.pool["pool"..tag])[acData.poolKey[1]])
                    --     end
                    --     for m,n in pairs(rdTb) do
                    --         G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                    --     end  
                    --     G_showRewardTip(rdTb,true)
                    -- end

                    self:updateUI()
                end
            end
        end

        local vo=acyurenjieVoApi:getAcVo()
        local function juanFun()
            socketHelper:foolday2018_donate("foolday_a"..tag,vo["curNum_a"..tag],getRawardCallback)--捐献
        end
        local function bigFun()
            socketHelper:foolday2018_donateBigReward(getRawardCallback)--大奖
        end
        if tag==4 then
            bigFun()
        else
            local hasNum=vo["curNum_a"..tag]
            local function goJuanFun()
                if hasNum>0 then
                    --没有军团提示玩家
                    if playerVoApi:getPlayerAid()==0 then
                        local smallD=smallDialog:new()
                        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),juanFun,getlocal("dialog_title_prompt"),getlocal("ac_wsjkh_tab2_lab8"),nil,self.layerNum+2)
                    else
                        juanFun()
                    end
                end
            end
            local btnStr="confirm"
            if hasNum>0 then
                btnStr="donateTTF"
            end
            G_showReward2(self.cfg.pool["pool"..tag],self.layerNum+1,CCSizeMake(600,650),true,getlocal("ac_yurenjie_lab12"),"",getlocal(btnStr),goJuanFun)
        end
    end 
    
    local mh=0
    local mh2=0
    local sxTb={G_VisibleSizeWidth*0.25,G_VisibleSizeWidth*0.5,G_VisibleSizeWidth*0.75}
    if G_isIphone5()==false and G_isIphoneX() == false then
        mh=-40
        mh2=-10
        sxTb={G_VisibleSizeWidth*0.35,G_VisibleSizeWidth*0.5,G_VisibleSizeWidth*0.65}
    end
    self.curNLbTb={}
    local iconTb=FormatItem(vo.iconTb)
    for sbIdx=1,3 do
        local sp = LuaCCSprite:createWithSpriteFrameName(iconTb[sbIdx].pic,btnClick)
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setTag(sbIdx)
        sp:setScale(0.8)
        sp:setTouchPriority(-(self.layerNum-1)*20-4);
        sp:setPosition(ccp(sxTb[sbIdx],360+mh))
        self.bgLayer:addChild(sp,7)

        local numLb=GetTTFLabel("",30)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(sp:getContentSize().width-5,0)
        sp:addChild(numLb)
        self.curNLbTb[sbIdx]=numLb
    end

    local function call4()
        btnClick(nil,nil,4)
    end
    local btnItem2=GetButtonItem("acLighttower_btn.png","acLighttower_btn.png","acLighttower_btn.png",call4,4,getlocal("ac_yurenjie_lab13"),25,11)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(320,200+mh2))
    self.bgLayer:addChild(btn2)
    self.allBtn=btnItem2

    local clkLb=GetTTFLabelWrap(getlocal("ac_yurenjie_lab9"),20,CCSizeMake(600,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    clkLb:setAnchorPoint(ccp(0.5,0.5))
    clkLb:setColor(ccc3(101,227,254))
    clkLb:setPosition(ccp(G_VisibleSizeWidth*0.5,200+mh2+75))
    self.bgLayer:addChild(clkLb)
    self.clkLb=clkLb
end

function acyurenjieTab1:updateUI()
    local vo = acyurenjieVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        else
            if self.arrLb1 then
                local fen1_cur=vo.itemPoint and vo.itemPoint.foolday_a1 or 0
                local fen1_max=self.cfg.supportNeed[1]
                local proStr1=fen1_cur.."/"..fen1_max
                local proStr11=getlocal("ac_yurenjie_lab17",{vo.dnr[1],self.cfg.rGetLimit})
                self.arrLb1:setString(proStr1)
                self.arrLb11:setString(proStr11)

                local fen2_cur=vo.itemPoint and vo.itemPoint.foolday_a2 or 0
                local fen2_max=self.cfg.supportNeed[2]
                local proStr2=fen2_cur.."/"..fen2_max
                local proStr22=getlocal("ac_yurenjie_lab17",{vo.dnr[2],self.cfg.rGetLimit})
                self.arrLb2:setString(proStr2)
                self.arrLb22:setString(proStr22)

                local fen3_cur=vo.itemPoint and vo.itemPoint.foolday_a3 or 0
                local fen3_max=self.cfg.supportNeed[3]
                local proStr3=fen3_cur.."/"..fen3_max
                local proStr33=getlocal("ac_yurenjie_lab17",{vo.dnr[3],self.cfg.rGetLimit})
                self.arrLb3:setString(proStr3)
                self.arrLb33:setString(proStr33)

                self.jfLb:setString(vo.jifen)

                local xcSp1V=fen1_cur>=fen1_max and vo.draw_a1==false and vo.dnr[1]<self.cfg.rGetLimit
                self.xcSp1:setVisible(xcSp1V)
                self:playDrawEff(1,xcSp1V)
                local xcSp2V=fen2_cur>=fen2_max and vo.draw_a2==false and vo.dnr[2]<self.cfg.rGetLimit
                self.xcSp2:setVisible(xcSp2V)
                self:playDrawEff(2,xcSp2V)
                local xcSp3V=fen3_cur>=fen3_max and vo.draw_a3==false and vo.dnr[3]<self.cfg.rGetLimit
                self.xcSp3:setVisible(xcSp3V)
                self:playDrawEff(3,xcSp3V)

                if fen1_cur>=fen1_max and fen2_cur>=fen2_max and fen3_cur>=fen3_max and vo.draw_b4==false and vo.dnr[4]<self.cfg.rGetLimit then
                    local proStr44=getlocal("ac_yurenjie_lab17",{vo.dnr[4],self.cfg.rGetLimit})
                    self.clkLb:setString(proStr44)
                    self.allBtn:setEnabled(true)
                else
                    if vo.draw_b4==true then
                        self.clkLb:setString(getlocal("ac_anniversary2_btn_got"))
                    elseif vo.dnr[4]>=self.cfg.rGetLimit then
                        self.clkLb:setString(getlocal("ac_yurenjie_lab11"))
                    end
                    self.allBtn:setEnabled(false)
                end

                self.curNLbTb[1]:setString("x"..vo.curNum_a1)
                self.curNLbTb[2]:setString("x"..vo.curNum_a2)
                self.curNLbTb[3]:setString("x"..vo.curNum_a3)

                self.tv2:reloadData()
            end

            if acyurenjieVoApi:acIsDrawTime()==true then
                self.touchDialogBg:setPosition(ccp(0,0))
            else
                self.touchDialogBg:setPosition(ccp(9999,0))
            end
        end
    end
end

function acyurenjieTab1:playDrawEff(idx,canDraw)
    if self.effTb[idx]==canDraw then
        do return end
    end
    self.effTb[idx]=canDraw
    local spTb={self.xcSp1,self.xcSp2,self.xcSp3}
    local tSp=spTb[idx]
    if canDraw==true then
        local fadeOut=CCFadeOut:create(1)
        local fadeIn=CCFadeIn:create(1)
        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
        local repeatForever=CCRepeatForever:create(seq)
        tSp:runAction(repeatForever)
    else
        tSp:stopAllActions()
        tSp:setVisible(false)
    end
end

function acyurenjieTab1:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH2)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acyurenjieVoApi:getAcVo()
    local cH=self.cellH2
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_yrj_bkg2.png",CCRect(10, 10, 1, 1),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,cH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(backSprie)

    local cmSize=25
    if G_isLongLanguage()==true then
      cmSize=20
    end
    
    local curNum=vo.task.num or 0
    local taskCfg=self.cfg.taskList[vo.task.id]
    local maxNum=taskCfg.num
    local canDraw=curNum>=maxNum
    local taskTitleStr="activity_chunjiepansheng_"..taskCfg.taskType.."_title"
    if taskCfg.taskType=="gb" then
        taskTitleStr="ac_lighttower_tab2_tkTitle1"
    end
    local titleStr=getlocal(taskTitleStr,{curNum,maxNum})
    local taskRd=FormatItem(taskCfg.reward,true,true)

    local titleLb=GetTTFLabelWrap(titleStr,cmSize,CCSizeMake(520,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0, 1))
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(ccp(20, cH-15))
    backSprie:addChild(titleLb)

    for k2,v2 in pairs(taskRd) do
      local icon,iconScale
      icon,iconScale=G_getItemIcon(v2,80,true,self.layerNum)
      icon:setTouchPriority(-(self.layerNum-1)*20-2)
      icon:setAnchorPoint(ccp(0,0))
      icon:setPosition(20+(k2-1)*90,10)
      backSprie:addChild(icon)
      local numLb=GetTTFLabel("x"..FormatNumber(v2.num),20)
      numLb:setAnchorPoint(ccp(1,0))
      numLb:setTag(88)
      numLb:setScale(1/iconScale)
      numLb:setPosition(icon:getContentSize().width-5,0)
      icon:addChild(numLb)
    end

    local function onClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            local acData=sData.data.foolday2018
            if ret==true and acData then
                acyurenjieVoApi:updata(acData)
                FormatItem2(taskCfg.reward,true,true)
            end
            self:updateUI()
        end

        if canDraw then
            socketHelper:foolday2018_pTaskReward(taskCfg.taskType,realSwitchSubTab)
        else
            G_goToDialog(taskCfg.taskType,self.layerNum+1,true)
        end
    end

    local btnStr="ac_lighttower_tab1_btn2"--去完成
    if canDraw then
        btnStr="movgaBindEmail_btn3"--领取奖励
    end

    local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",onClick,k,getlocal(btnStr),25)
    buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(0.5,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(ccp(backSprie:getContentSize().width-80,5))
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(buyBtn)

    local proLb=GetTTFLabel(vo.c.."/"..self.cfg.taskLimit,20)
    proLb:setAnchorPoint(ccp(1,0))
    proLb:setColor(G_ColorWhite)
    proLb:setPosition(ccp(backSprie:getContentSize().width-15,65))
    backSprie:addChild(proLb)

    local function refreshFun()
        local vo=acyurenjieVoApi:getAcVo()
        local costCfg=self.cfg.refreshCost
        local rcostNum=costCfg[vo.rn+1] or costCfg[#costCfg]
        if rcostNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,rcostNum-playerVoApi:getGems(),self.layerNum+1,rcostNum,nil)
            return
        end
        local function rFun()
            local function getRawardCallback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData.data.foolday2018 then
                        acyurenjieVoApi:updata(sData.data.foolday2018)

                        playerVoApi:setGems(playerVoApi:getGems()-rcostNum)
                    end
                    self:updateUI()
                end
            end
            socketHelper:foolday2018_refreshTask(getRawardCallback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rFun,getlocal("activity_nationalDay_tab1_centerBtnLab"),getlocal("ac_yurenjie_lab5",{rcostNum}),nil,self.layerNum+1,nil,nil,function()end,getlocal("confirm"),getlocal("cancel"))
    end
    local refreshItem=GetButtonItem("acmidautumn_refreshbtn.png","acmidautumn_refreshbtn.png","acmidautumn_refreshbtn.png",refreshFun)
    refreshItem:setScale(0.5)
    refreshItem:setAnchorPoint(ccp(1,1))
    local refreshBtn = CCMenu:createWithItem(refreshItem)
    refreshBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height-10))
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:addChild(refreshBtn)
    
    if vo.c>=self.cfg.taskLimit then
        proLb:setString(getlocal("ac_yurenjie_lab10"))
        proLb:setColor(G_ColorRed)
        buyItem:setEnabled(false)
        refreshItem:setEnabled(false)
    else
        buyItem:setEnabled(true)
        refreshItem:setEnabled(true)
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

function acyurenjieTab1:daDian(type)
    -- 领取大奖次数。（ac_yurenjie_3）
    local events={}
    if type==3 then
        events={ac_yurenjie_3={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acyurenjieTab1:dispose()
    -- if self.bgLayer then
    --     self.bgLayer:removeFromParentAndCleanup(true)
    --     self.bgLayer=nil
    -- end
end
