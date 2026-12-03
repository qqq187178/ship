acWsjkhTab1=commonDialog:new()

function acWsjkhTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

    self:init()
	return nc
end	

function acWsjkhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acWsjkhTab1:initView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    local infoBkg = G_addSp_noPlist(self.bgLayer, "public/acWsjkh/acWsjkh_tab1Banner.png", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    -- local acLabel = GetTTFLabel(getlocal("ac_wsjkh_time_lb1"),25)
    -- acLabel:setAnchorPoint(ccp(0.5, 0.5))
    -- acLabel:setColor(ccc3(255,180,0))
    -- acLabel:setPosition(ccp(G_getW(infoBkg)*0.5,G_getH(infoBkg)-80))
    -- infoBkg:addChild(acLabel)

    local descBg = G_addScale9Sp(infoBkg, ccp(G_getW(infoBkg)-10, 60), "acWsjkh_blackBg.png", CCRect(46,12,1,1), CCSizeMake(395, 95), {anchorCcp=ccp(1,0), chilNum=1})

    local vo = acWsjkhVoApi:getAcVo()
    local destr2="ac_wsjkh_tab1_desc"
    if vo.appear and vo.appear==2 then
        destr2="ac_wsjkh2_tab1_desc"
    end
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(descBg)-20, G_getH(descBg)-20),getlocal(destr2),G_getLS(20, 18),kCCTextAlignmentLeft)
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setPosition(ccp(10,10))
    descBg:addChild(desTv)
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)

    local acVo = acWsjkhVoApi:getAcVo()
    local timeStr=acWsjkhVoApi:getTimeStr2()
    local messageLabel=GetTTFLabel(getlocal("ac_wsjkh_time_lb1").." "..timeStr,G_getLS(20, 18))
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    -- messageLabel:setColor(ccc3(255,180,0))
    messageLabel:setPosition(ccp(G_getW(infoBkg)*0.5, G_getH(infoBkg)-90))
    infoBkg:addChild(messageLabel)

    local function infoFun()
        local td=smallDialog:new()
        local tabStr = nil 
		local vo = acWsjkhVoApi:getAcVo()
        if vo.appear and vo.appear==2 then
            tabStr ={"\n",getlocal("ac_wsjkh_tab1_info3"),"\n",getlocal("ac_wsjkh2_tab1_info2"),"\n",getlocal("ac_wsjkh_tab1_info1"),"\n"}
        else
            tabStr ={"\n",getlocal("ac_wsjkh_tab1_info3"),"\n",getlocal("ac_wsjkh_tab1_info2"),"\n",getlocal("ac_wsjkh_tab1_info1"),"\n"}
        end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoFun,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,0.5))
    menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
    menuDesc:setPosition(ccp(infoBkg:getContentSize().width-50, messageLabel:getPositionY()))
    infoBkg:addChild(menuDesc)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-355-30),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,30))--40
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    if acWsjkhVoApi:canPlay()==false then
        local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
        touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
        local rect=CCSizeMake(640,G_VisibleSizeHeight-150)
        touchDialogBg:setContentSize(rect)
        touchDialogBg:setOpacity(255)
        touchDialogBg:setAnchorPoint(ccp(0.5,0))
        touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,0)
        self.bgLayer:addChild(touchDialogBg,20);

        local acLabel = GetTTFLabel(getlocal("acOver"),30)
        acLabel:setAnchorPoint(ccp(0.5,0.5))
        acLabel:setColor(ccc3(255,180,0))
        acLabel:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
        touchDialogBg:addChild(acLabel)
    end
end

function acWsjkhTab1:eventHandler( handler,fn,idx,cel )
  local bkgH = 130
  local cellW = G_VisibleSizeWidth-20
  local cellH = 780
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(cellW,cellH)-- -100
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWsjkhVoApi:getAcVo()
    local strSize = G_getLS(20, 18)
    local needHeightPos = 0

    local capInSet = CCRect(285, 100, 10, 5)
    local backSprie1 = G_addScale9Sp(cell, ccp(cellW/2,cellH), "bagItemBg2.png", capInSet, CCSizeMake(cellW, bkgH), {anchorCcp=ccp(0.5, 1), chilNum=1})
    G_addSp(backSprie1, ccp(G_getW(backSprie1),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})

    local function callFun()
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        end
        return false
    end
    
    local item1=FormatItem(vo.itemTb[1])[1]
    local headPic = G_getItemIcon(item1,80,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
    headPic:setTouchPriority(-(self.layerNum-1)*20-2)
    headPic:setPosition(ccp(10,bkgH*0.5))
    headPic:setAnchorPoint(ccp(0,0.5))
    backSprie1:addChild(headPic)

    local upShowStrWrap = GetTTFLabelWrap(getlocal("ac_wsjkh_tab1_lb1"),strSize,CCSizeMake(cellW-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    upShowStrWrap:setAnchorPoint(ccp(0,0.5))
    upShowStrWrap:setPosition(ccp(125,bkgH*0.5))
    backSprie1:addChild(upShowStrWrap, 2)

    local backSprie2 = G_addScale9Sp(cell, ccp(cellW/2,cellH-bkgH-5), "bagItemBg2.png", capInSet, CCSizeMake(cellW, bkgH), {anchorCcp=ccp(0.5, 1), chilNum=1})
    G_addSp(backSprie2, ccp(G_getW(backSprie2),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=1})


    local item2=FormatItem(vo.itemTb[2])[1]
    local head2Pic = G_getItemIcon(item2,80,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
    head2Pic:setTouchPriority(-(self.layerNum-1)*20-2)
    head2Pic:setPosition(ccp(10,bkgH*0.5))
    head2Pic:setAnchorPoint(ccp(0,0.5))
    backSprie2:addChild(head2Pic)

    local upTwoStr = GetTTFLabelWrap(getlocal("ac_wsjkh_tab1_lb2"),strSize,CCSizeMake(cellW-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    upTwoStr:setAnchorPoint(ccp(0,0.5))
    upTwoStr:setPosition(ccp(120,bkgH*0.5))
    backSprie2:addChild(upTwoStr, 2) 

    local sy=backSprie2:getPositionY()-backSprie2:getContentSize().height-5
    self:initDownBg(cell,sy,cellW)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acWsjkhTab1:initDownBg(cell,sy,cellW)
    local vo=acWsjkhVoApi:getAcVo()
    local strSizeD2 = 22
    local frSize = 18
    if G_isLongLanguage()==false then
        strSizeD2 =28
        frSize = 20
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

        local acVo=acWsjkhVoApi:getAcVo()
        local eachCost = acVo.buyCostNum

        local function callFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.wsjkh then
                acWsjkhVoApi:updata(sData.data.wsjkh) 
                self:updateUI()
                if sData.data.wsjkh.reward then
                    FormatItem2(sData.data.wsjkh.reward,true,true)
                end
            end
        end

        if tag == 1 then
            -- 选择数量
            local countsByTotal = acVo.drawLimit or 0 -- 购买上限
            local curBuyNum = acVo.drawEdNum  -- 已经购买的次数
            local leftN = math.max(0, countsByTotal-curBuyNum)

            local resKey = "gems"

            local costInfo = {u={}}
            costInfo.u[resKey] = eachCost
            local costFormat = FormatItem(costInfo)[1]

            local ownNum = playerVoApi:getResByType(resKey)
            if ownNum < eachCost then
                GemsNotEnoughDialog(nil,nil,eachCost-playerVoApi:getGems(),self.layerNum+2, eachCost)
                do return end
            end
            
            local function selectCallBack(num)
                local totalCost = num * eachCost
                local function buyCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.wsjkh then
                        -- 资源刷新
                        playerVoApi:useResNum(resKey, totalCost)
                        if sData.data.wsjkh.reward then
                            FormatItem2(sData.data.wsjkh.reward,true,true)
                        end
                        acWsjkhVoApi:updata(sData.data.wsjkh) 
                        self:updateUI()
                    end
                end

                local function buyFunc()
                    socketHelper:wsjkh_buygift(buyCallBack, num)
                end
                G_checkGem(totalCost,getlocal("championshipWar_second_tip_des",{totalCost}),self.layerNum+1,buyFunc)
            end
     
            local selectMax = math.min(math.floor(ownNum/eachCost), leftN)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfExchangeSD"
            local td = acCskfExchangeSD:new(selectCallBack, costFormat, costFormat, eachCost)
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("donateBorderTitle"), width = 540, height = 512, noTouch = true, selectMax=selectMax, maxCanBuyNum=leftN, cfgLimitNum=limit, exchangeType="wsjkh", dataTb={}}
            params.btnStr = getlocal("confirm")
            td:init(params)
        elseif tag ==2 then
            --todo draw
            socketHelper:wsjkh_chargereward(callFun)
        elseif tag ==3 then
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end
    
    local middleBg = G_addScale9Sp(cell, ccp(cellW/2,sy), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(cellW, 170), {anchorCcp=ccp(0.5, 1), chilNum=1})
    local titleBg = G_addSp(middleBg, ccp(0, G_getH(middleBg)+10), "acWsjkh_tiltleBg.png", {anchorCcp=ccp(0, 1), childNum=1, scale=1})

    local str11="ac_wsjkh_tab1_lb3"
    if vo.appear and vo.appear==2 then
        str11="ac_wsjkh2_tab1_lb3"
    end
    local middleTitle = GetTTFLabel(getlocal(str11),G_getLS(20, 18))
    middleTitle:setAnchorPoint(ccp(0, 0.5))
    middleTitle:setPosition(ccp(110, 17))
    middleTitle:setColor(ccc3(227,213,135))
    titleBg:addChild(middleTitle) 

    local middleShow = FormatItem(vo.tab1_ItemTb1,true,true)
    local len = SizeOfTable(middleShow)
    for i=1,len do
        local function callFun()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        
        local middlePic,scale,bg = G_getItemIcon(middleShow[i],80,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
        middlePic:setTouchPriority(-(self.layerNum-1)*20-2)
        middlePic:setPosition(ccp(10+90*(i-1),40))
        middlePic:setAnchorPoint(ccp(0,0))
        middleBg:addChild(middlePic)
        -- G_dayin(middleShow)
        if middleShow[i].key=="p4750" then
            bg:setScale(90/bg:getContentSize().width/scale)
        end
    end

    local btnStr=getlocal("buy")
    if acWsjkhVoApi:canPlay()==false then
        btnStr=getlocal("dailyAnswer_tab1_question_title3")
    end
    local recevBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,1,btnStr,25)
    recevBtn:setAnchorPoint(ccp(1,0))
    recevBtn:setScale(1)
    local recevMenu=CCMenu:createWithItem(recevBtn)
    recevMenu:setPosition(ccp(middleBg:getContentSize().width-10,15))
    recevMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    middleBg:addChild(recevMenu)

    local cost1=vo.buyCostNum
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    -- goldIcon1:setScale(1.5)
    goldIcon1:setPosition(recevBtn:getContentSize().width/2+10,recevBtn:getContentSize().height+15)
    recevBtn:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(cost1, 20)
    costLb1:setAnchorPoint(ccp(1, 0.5))
    costLb1:setPosition(ccp(recevBtn:getContentSize().width/2,recevBtn:getContentSize().height+15))
    recevBtn:addChild(costLb1)

    local countsByTotal = vo.drawLimit or 0
    local lastRecCountsStr = GetTTFLabelWrap(getlocal("ac_wsjkh_tab1_lb4",{math.max(countsByTotal-vo.drawEdNum,0),countsByTotal}),frSize,CCSizeMake(middleBg:getContentSize().width*0.65,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    lastRecCountsStr:setAnchorPoint(ccp(0,0.5))
    lastRecCountsStr:setPosition(ccp(10,20))
    middleBg:addChild(lastRecCountsStr)
    if countsByTotal-vo.drawEdNum<=0 or acWsjkhVoApi:canPlay()==false then
        recevBtn:setEnabled(false)
    end


    local downBg = G_addScale9Sp(cell, ccp(cellW/2, middleBg:getPositionY()-G_getH(middleBg)-15), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(cellW, 190), {anchorCcp=ccp(0.5, 1), chilNum=1})
    local titleBg2 = G_addSp(downBg, ccp(0, G_getH(downBg)+10), "acWsjkh_tiltleBg.png", {anchorCcp=ccp(0, 1), childNum=1, scale=1})

    local titleSize = 18
    if G_isLongLanguage()==false then
        titleSize = 20
    end
    local needCost = vo.needCost
    local downTitle = GetTTFLabel(getlocal("activity_sweettrouble_secondRecharge",{needCost}),titleSize)
    downTitle:setAnchorPoint(ccp(0, 0.5))
    downTitle:setPosition(ccp(110, 17))
    downTitle:setColor(ccc3(227,213,135))
    titleBg2:addChild(downTitle) 

    local totalShow = FormatItem(vo.tab1_ItemTb2,true,true)
    local len = SizeOfTable(totalShow)
    for i=1,len do
        local function callFun()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        downPic = G_getItemIcon(totalShow[i],80,true,self.layerNum+1,callFun,nil,nil,nil,nil,true)
        downPic:setTouchPriority(-(self.layerNum-1)*20-2)
        downPic:setPosition(ccp(10+90*(i-1),65))
        downPic:setAnchorPoint(ccp(0,0))
        downBg:addChild(downPic)
    end

    local canDrawNum=math.floor(vo.totalPayNum/needCost)-vo.drawEdPayNum
    local btnStr=getlocal("newGiftsReward")
    if canDrawNum>0 then
        btnStr=getlocal("ac_allianceshare_lab4",{canDrawNum})
    end
    if acWsjkhVoApi:canPlay()==false then
        btnStr=getlocal("dailyAnswer_tab1_question_title3")
    end
    local recevBtn2=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touch,2,btnStr,25)
    recevBtn2:setAnchorPoint(ccp(1,0))
    recevBtn2:setScale(1)
    local recevMenu2=CCMenu:createWithItem(recevBtn2)
    recevMenu2:setPosition(ccp(downBg:getContentSize().width-10,5))
    recevMenu2:setTouchPriority(-(self.layerNum-1)*20-2)
    recevMenu2:setTag(224)
    downBg:addChild(recevMenu2)
    if canDrawNum > 0 and acWsjkhVoApi:canPlay()==true then
        recevBtn2:setEnabled(true)
    else
        recevBtn2:setEnabled(false)
    end

    local rechargeNum = vo.totalPayNum%needCost
    local percentStr = rechargeNum.."/"..needCost
    local percent = rechargeNum/needCost*100
    if percent>needCost then
        percent=needCost
    end
    local proScaleX=1.2
    local proScaleY = 1.1
    local progress=nil
    if progress ==nil then
        AddProgramTimer(downBg,ccp(10,20),225,226,percentStr,"acWsjkh_newProBg.png","acWsjkh_newPro.png",227,proScaleX,proScaleY)--225 前面图片 226 数字 227 背景图片
        progress =downBg:getChildByTag(225)
        local progressBg = downBg:getChildByTag(227)
        progress:setAnchorPoint(ccp(0,0.5))
        progressBg:setAnchorPoint(ccp(0,0.5))
        progress =tolua.cast(progress,"CCProgressTimer")
    end
    progress:setPercentage(percent)
    local proLb = progress:getChildByTag(226)
    if proLb and tolua.cast(proLb,"CCLabelTTF") then
        proLb:setAnchorPoint(ccp(0, 0))
        proLb:setPosition(ccp(0, 20))
        proLb:setString(percentStr)
    end

    rewardBtn =GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",touch,3,getlocal("recharge"),25);
    rewardBtn:setScale(0.8)
    local rewardMenu=CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(ccp(downBg:getContentSize().width*0.5,-35))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    downBg:addChild(rewardMenu)  

end

function acWsjkhTab1:updateUI()
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acWsjkhTab1:dispose()
    G_rj("public/acWsjkh/acWsjkh_tab1Banner.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end