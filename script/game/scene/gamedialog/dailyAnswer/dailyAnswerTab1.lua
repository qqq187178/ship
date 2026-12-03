dailyAnswerTab1 = {}

function dailyAnswerTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.questionTitle = nil
	self.countDownLabel = nil
	self.loadingBar = nil
	self.loadingBarBg = nil
	self.recentLabelNum = nil
	self.recentLabelRank = nil
	self.answerLabel1=nil
	self.answerLabel2=nil
	self.notStartLabel1=nil
	self.notStartLabel2=nil
	self.selectBg1=nil
	self.selectBg2=nil
	self.tvSize = nil
	self.tv1 = nil
	self.tv2 = nil
	self.tv1Num = 0
	self.tv2Num = 0
	self.answerIsStart = false -- 游戏是否开始
	self.answerIsEnd = nil --游戏是否结束
	self.questionCountDownNum = nil
	self.resultCountDownNum = nil
	self.startCountDownNum = nil
	self.numberOfQuestion=0
	self.iscomputingResult=false

	return nc
end

function dailyAnswerTab1:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum

	local function callback(fn,data)
    	local ret,sData = base:checkServerData(data)
    	
    	if ret==true then
    		if sData.data==nil then 
    			return        		                  
            end
    	end

    	-- dailyAnswerVoApi:clear()

    	if sData.data.meiridati~=nil and sData.data.meiridati.rightRank~=nil then
    		dailyAnswerVoApi:setNumberOfQuestion(sData.data.meiridati.rightRank[3])
    		
    		dailyAnswerVoApi:setRankList(sData.data.meiridati.rightRank)
    		dailyAnswerVoApi:setRankList(sData.data.meiridati.errorRank)
    		
    	else
    	
    		if sData.data.meiridati.info~=nil and sData.data.meiridati.info.info~=nil and sData.data.meiridati.info.info.flag~=nil then
    			dailyAnswerVoApi:setFlag(sData.data.meiridati.info.info.flag)
    		end

    	end
    	dailyAnswerVoApi:setDtype(sData.data.meiridati.info.info.dtype)
		dailyAnswerVoApi:setChoice(sData.data.meiridati.info.info.choice)
		dailyAnswerVoApi:setRank(sData.data.meiridati.info.rank)
		dailyAnswerVoApi:setScore(sData.data.meiridati.info.score)
    	dailyAnswerVoApi:setTime(sData.ts)
    	dailyAnswerVoApi:setNowRank(sData.data.meiridati.nowRank)


    	local function callBack1(fn,data)
    		local ret,sData = base:checkServerData(data)
    	
	    	if ret==true then
	    		if sData.data==nil then 
	    			return        		                  
	            end
	    	end
	    	if sData.data and sData.data.meiridati and sData.data.meiridati.titlelist then
		    	dailyAnswerVoApi:setQuestionList(sData.data.meiridati.titlelist)
		    end
	    	
    		self:initLayer()
    	end 	
		socketHelper:dailyAnswerGetTitlelist(callBack1)
    end

	socketHelper:dailyAnswerGetUserStatus(callback)
	return self.bgLayer
end

function dailyAnswerTab1:initLayer()
	self:checkStartState(dailyAnswerVoApi:getTime())

	local function itemTouch()
		PlayEffect(audioCfg.mouseClick)
	    local tabStr={}
	    local td=smallDialog:new()
	    local vo =dailyActivityVoApi:getActivityVo("dailychoice")
	    local time1 = string.format("%02d:%02d",vo.st[1],vo.st[2])
	    tabStr = {"\n",getlocal("dailyAnswer_tab1_instruction3"),"\n",getlocal("dailyAnswer_tab1_instruction2"),"\n",getlocal("dailyAnswer_tab1_instruction1",{time1}),"\n"}
	    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
	    sceneGame:addChild(dialog,self.layerNum+1)
	end

	local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",itemTouch,nil,nil,0)
	menuItemDesc:setAnchorPoint(ccp(1,1))
	-- menuItemDesc:setScale(0.8)
	local menuDesc=CCMenu:createWithItem(menuItemDesc)
	menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
	menuDesc:setPosition(ccp(120, G_VisibleSizeHeight - 180))
	self.bgLayer:addChild(menuDesc)

	local function touch()
    end
    local capInSet = CCRect(20, 20, 10, 10)
    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",capInSet,touch)
    descBg:setContentSize(CCSizeMake(430,250))
    descBg:setAnchorPoint(ccp(0,0))
    descBg:setPosition(ccp(180,self.bgLayer:getContentSize().height- 450))
    self.bgLayer:addChild(descBg,1)

    local bookSp = CCSprite:createWithSpriteFrameName("mainBtnHelp.png")
    descBg:addChild(bookSp)
    bookSp:setAnchorPoint(ccp(0,0.5))
    bookSp:setPosition(ccp(60,descBg:getContentSize().height/2))

    local characterSp = CCSprite:createWithSpriteFrameName("GuideCharacter.png") --姑娘
    characterSp:setAnchorPoint(ccp(0,0))
    characterSp:setPosition(ccp(20,self.bgLayer:getContentSize().height - 450))
    self.bgLayer:addChild(characterSp,5)

    local questionTitleStr = getlocal("dailyAnswer_tab1_question_title1")
    if self.numberOfQuestion~= 0 then
    	questionTitleStr = getlocal("dailyAnswer_tab1_question_title2",{self.numberOfQuestion})
    end

    local qLabelH = descBg:getContentSize().height-15
    local qLabelW = descBg:getContentSize().width/2-40
    self.questionTitle = GetTTFLabelWrap(questionTitleStr,30,CCSizeMake(270,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.questionTitle:setPosition(ccp(qLabelW-20,qLabelH))
    self.questionTitle:setColor(G_ColorYellowPro)
    self.questionTitle:setAnchorPoint(ccp(0,1))
    descBg:addChild(self.questionTitle)

    local vo =dailyActivityVoApi:getActivityVo("dailychoice")
    local time1 = string.format("%02d:%02d",vo.st[1],vo.st[2])
    local questionStr = getlocal("dailyAnswer_tab1_question_des",{time1})
    if self.numberOfQuestion~= 0 then
    	questionStr = tikuCfg[dailyAnswerVoApi:getQuestionById(self.numberOfQuestion)]
    end
    self.desTv, self.desLabel = G_LabelTableView(CCSizeMake(270, 180),questionStr,25,kCCTextAlignmentLeft)
 	descBg:addChild(self.desTv)
    self.desTv:setPosition(ccp(qLabelW-30,10))
    self.desTv:setAnchorPoint(ccp(0.5,1))
    self.desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.desTv:setMaxDisToBottomOrTop(100) 

	local backSprie =CCSprite:createWithSpriteFrameName("LineCross.png")
	backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 3))
	backSprie:ignoreAnchorPointForPosition(false);
	backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-460))
	self.bgLayer:addChild(backSprie)

	for i=1,2 do
		local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png")
		self.bgLayer:addChild(bgSp)
		bgSp:setScaleY(5.3)
		bgSp:setScaleX(3)

		if i==1 then
			bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2-150,G_VisibleSizeHeight-510))	
		else
			bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2+180,G_VisibleSizeHeight-510))
		end
	end

	local answerStr1 = getlocal("dailyAnswer_tab1_answer1",{getlocal("dailyAnswer_tab1_answer_tip")})
	if self.numberOfQuestion~=0 then
		answerStr1 = getlocal("dailyAnswer_tab1_answer1",{tikuCfg[dailyAnswerVoApi:getAnswerLeftById(self.numberOfQuestion)]})
	end

	self.answerLabel1=GetTTFLabelWrap(answerStr1,25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.bgLayer:addChild(self.answerLabel1)
	self.answerLabel1:setPosition(ccp(self.bgLayer:getContentSize().width/4,G_VisibleSizeHeight-510))

	local answerStr2 = getlocal("dailyAnswer_tab1_answer2",{getlocal("dailyAnswer_tab1_answer_tip")})
	if self.numberOfQuestion~=0 then
		answerStr2 = getlocal("dailyAnswer_tab1_answer2",{tikuCfg[dailyAnswerVoApi:getAnswerRightById(self.numberOfQuestion)]})

	end
	self.answerLabel2 = GetTTFLabelWrap(answerStr2,25,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	self.bgLayer:addChild(self.answerLabel2)
	self.answerLabel2:setPosition(ccp(self.bgLayer:getContentSize().width/4*3,G_VisibleSizeHeight-510))


	local armySp = CCSprite:createWithSpriteFrameName("ArmyGroupIcon.png")
	self.bgLayer:addChild(armySp)
	armySp:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-480))
	armySp:setScale(1.2)

	local function countDownSpClick()
  	end	
	local countDownSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),countDownSpClick)
	countDownSp:setAnchorPoint(ccp(0.5,1))
	countDownSp:setScaleX(0.6)
	countDownSp:setScaleY(0.5)
	countDownSp:setPosition(ccp(self.bgLayer:getContentSize().width/2, G_VisibleSizeHeight - 500))
	self.bgLayer:addChild(countDownSp)

	-- 倒计时label
	local countDownStr="∞"
	if self.questionCountDownNum then
		self.countDownStr = self.questionCountDownNum
	end
	if self.resultCountDownNum then
		self.countDownStr = self.resultCountDownNum
	end
	if self.startCountDownNum then
		self.countDownStr = self.startCountDownNum
	end
	self.countDownLabel = GetTTFLabel(countDownStr,30)
	self.bgLayer:addChild(self.countDownLabel)
	self.countDownLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2, G_VisibleSizeHeight - 523))

	local function touchOneItem()
		if G_checkClickEnable()==false then
			do
			  return
			end
		else
		base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        -- 判断游戏是否结束
        if self.answerIsEnd then 
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_btn_tip2"),30)
        	self:endOfQuestion()
        	return
        end

        -- 判断游戏是否开始
        if not self.answerIsStart then 
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_btn_tip1"),30)
        	return
        end

        

        local function callback(fn,data)
        	local ret,sData = base:checkServerData(data)
        	
        	if ret==true then
        		if sData.data==nil then 
        			return        		                  
                end
        	end
        end
        local flag = self:checkTrueOrFalse(self.numberOfQuestion)
        if flag then 
        	socketHelper:dailyAnswerChoice(self.numberOfQuestion, 1, callback)
        else
        	 socketHelper:dailyAnswerChoice(self.numberOfQuestion, 2, callback)
        end
        self.selectOneItem:setEnabled(false)
        self.selectTwoItem:setVisible(false)
        self.selectBg1:setVisible(true)
		
	end
	self.selectOneItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchOneItem,nil,getlocal("dailyAnswer_tab1_btn"),25)
	self.selectOneItem:setAnchorPoint(ccp(0,0))
	local selectOneBtn=CCMenu:createWithItem(self.selectOneItem);
	selectOneBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	local oneBtnWidth = 70
	if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="en" then
		oneBtnWidth =30
	end
	selectOneBtn:setPosition(ccp(oneBtnWidth,30))
	self.bgLayer:addChild(selectOneBtn)

	local function touchTwoItem()
		if G_checkClickEnable()==false then
			do
			  return
			end
		else
		base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)

        -- 判断游戏是否结束
        if self.answerIsEnd then 
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_btn_tip2"),30)
        	self:endOfQuestion()
        	return
        end

        -- 判断游戏是否开始
        if not self.answerIsStart then 
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_btn_tip1"),30)
        	return
        end        

        local function callback(fn,data)
        	local ret,sData = base:checkServerData(data)

        	if ret==true then
        		if sData.data==nil then 
        			return        		                  
                end
        	end

        end
        local flag = self:checkTrueOrFalse(self.numberOfQuestion)
        if flag then 
        	socketHelper:dailyAnswerChoice(self.numberOfQuestion, 2, callback)
        else
        	 socketHelper:dailyAnswerChoice(self.numberOfQuestion, 1, callback)
        end
        self.selectTwoItem:setEnabled(false)
        self.selectOneItem:setVisible(false)
        self.selectBg2:setVisible(true)
        
       
	end
	self.selectTwoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",touchTwoItem,nil,getlocal("dailyAnswer_tab1_btn"),25)
	self.selectTwoItem:setAnchorPoint(ccp(1,0))
	local selectTwoBtn=CCMenu:createWithItem(self.selectTwoItem);
	selectTwoBtn:setTouchPriority(-(self.layerNum-1)*20-4);
	local twoBtnWidth = 70
	if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="en" then
		twoBtnWidth =30
	end
	selectTwoBtn:setPosition(ccp(self.bgLayer:getContentSize().width-twoBtnWidth,30))
	self.bgLayer:addChild(selectTwoBtn)
	

	local yingH = 255
	if (G_isIphone5() == true) then
		yingH = 350
	elseif G_isIphoneX() == true then
		yingH = 400
	end
	local yingBg1 = CCSprite:createWithSpriteFrameName("LegionCopyEagle.png")
	self.bgLayer:addChild(yingBg1)
	yingBg1:setPosition(ccp(self.bgLayer:getContentSize().width/4,yingH))

	local yingBg2 = CCSprite:createWithSpriteFrameName("LegionCopyEagle.png")
	self.bgLayer:addChild(yingBg2)
	yingBg2:setPosition(ccp(self.bgLayer:getContentSize().width/4*3,yingH))

	local function touchPaihang()
	end
	local paihangCh = 290
	if (G_isIphone5() == true) then
		paihangCh = 450
	elseif G_isIphoneX() == true then
		paihangCh = 480
	end

	local paihangBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touchPaihang)
	paihangBg1:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
	paihangBg1:setPosition(ccp(self.bgLayer:getContentSize().width/4,yingH))
	self.bgLayer:addChild(paihangBg1)
	self.tvSize = CCSizeMake(paihangBg1:getContentSize().width-10,paihangBg1:getContentSize().height-20)

	self.selectBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),touchPaihang)
    self.selectBg1:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
    self.selectBg1:setPosition(ccp(paihangBg1:getContentSize().width/2,paihangBg1:getContentSize().height/2))
    paihangBg1:addChild(self.selectBg1)
    self.selectBg1:setVisible(false)
	

	self.animiSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("arrange1.png",CCRect(20, 20, 10, 10),touchPaihang)
	self.animiSp1:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
	self.animiSp1:setPosition(ccp(self.bgLayer:getContentSize().width/4,yingH))
	self.bgLayer:addChild(self.animiSp1)
	self.animiSp1:setVisible(false)
	


	local function callBack1(...)
		return self:eventHandler1(...)
	end
	local hd1= LuaEventHandler:createHandler(callBack1)
 	self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(paihangBg1:getContentSize().width-10,paihangBg1:getContentSize().height-70),nil)
	self.tv1:setAnchorPoint(ccp(0,0))
	self.tv1:setPosition(ccp(10,50))
	self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	self.tv1:setMaxDisToBottomOrTop(100)
	paihangBg1:addChild(self.tv1,1)

	local recentAnswerStr1 = getlocal("dailyAnswer_tab1_recentAnswer",{0})
	local recentAnswerStr2 = getlocal("dailyAnswer_tab1_recentAnswer",{0})
	if self:checkTrueOrFalse(self.numberOfQuestion) then
		recentAnswerStr1 = getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)})
		recentAnswerStr2 = getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)})
	else
		recentAnswerStr1 = getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)})
		recentAnswerStr2 = getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)})
	end



	self.recentAnswer1Label = GetTTFLabel(recentAnswerStr1,25)
	paihangBg1:addChild(self.recentAnswer1Label)
	self.recentAnswer1Label:setPosition(ccp(paihangBg1:getContentSize().width/2,30))

	self.notStartLabel1 = GetTTFLabel(getlocal("dailyAnswer_tab1_question_title1"),30)
	self.notStartLabel1:setPosition(paihangBg1:getContentSize().width/2,paihangBg1:getContentSize().height/2)
	self.notStartLabel1:setColor(G_ColorYellowPro)
	paihangBg1:addChild(self.notStartLabel1)


	local paihangBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touchPaihang)
	paihangBg2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
	paihangBg2:setPosition(ccp(self.bgLayer:getContentSize().width/4*3,yingH))
	self.bgLayer:addChild(paihangBg2)

	self.selectBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),touchPaihang)
    self.selectBg2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
    self.selectBg2:setPosition(ccp(paihangBg2:getContentSize().width/2,paihangBg2:getContentSize().height/2))
    paihangBg2:addChild(self.selectBg2)
    self.selectBg2:setVisible(false)

    self.animiSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("arrange1.png",CCRect(20, 20, 10, 10),touchPaihang)
	self.animiSp2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width/2-50, paihangCh))
	self.animiSp2:setPosition(ccp(self.bgLayer:getContentSize().width/4*3,yingH))
	self.bgLayer:addChild(self.animiSp2)
	self.animiSp2:setVisible(false)

	local function callBack2(...)
		return self:eventHandler2(...)
	end
	local hd2= LuaEventHandler:createHandler(callBack2)
 	self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(paihangBg2:getContentSize().width-10,paihangBg2:getContentSize().height-70),nil)
	self.tv2:setAnchorPoint(ccp(0,0))
	self.tv2:setPosition(ccp(10,50))
	self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
	self.tv2:setMaxDisToBottomOrTop(100)
	paihangBg2:addChild(self.tv2,1)

	
	self.recentAnswer2Label = GetTTFLabel(recentAnswerStr2,25)
	paihangBg2:addChild(self.recentAnswer2Label)
	self.recentAnswer2Label:setPosition(ccp(paihangBg1:getContentSize().width/2,30))

	self.notStartLabel2 = GetTTFLabel(getlocal("dailyAnswer_tab1_question_title1"),30)
	self.notStartLabel2:setPosition(paihangBg2:getContentSize().width/2,paihangBg2:getContentSize().height/2)
	self.notStartLabel2:setColor(G_ColorYellowPro)
	paihangBg2:addChild(self.notStartLabel2)

	if self.answerIsEnd or self.answerIsStart then
		self.notStartLabel1:setVisible(false)
		self.notStartLabel2:setVisible(false)		
	end

	if self.answerIsEnd or self.answerIsStart~=true then
		self.recentAnswer1Label:setVisible(false)
		self.recentAnswer2Label:setVisible(false)
	end

	local barH = paihangCh-38
	local barWScale = 0.67
	if (G_isIphone5() == true or G_isIphoneX() == true) then
		barH = paihangCh-100
		barWScale = 1.04
	end 

	-- 进度条
	AddProgramTimer(self.bgLayer,ccp(self.bgLayer:getContentSize().width/2,barH),110,nil,nil,"VipIconYellowBarBg.png","VipIconYellowBar.png",111,barWScale,nil)
	self.loadingBar = tolua.cast(self.bgLayer:getChildByTag(110),"CCProgressTimer")
	self.loadingBarBg = tolua.cast(self.bgLayer:getChildByTag(111),"CCSprite")
	self.loadingBarBg:setRotation(90)
	self.loadingBar:setRotation(90)
	self.loadingBar:setMidpoint(ccp(1,0))
	self.loadingBar:setPercentage(100)

	-- 当前积分
	local recentStr1 = getlocal("dailyAnswer_tab1_recentLabelNum",{dailyAnswerVoApi:getScore()})
	local recentStr2 = getlocal("dailyAnswer_tab1_recentLabelRank",{dailyAnswerVoApi:getNowRank()})
	if dailyAnswerVoApi:getNowRank()==0  then		
		recentStr2 = getlocal("dailyAnswer_tab1_recentLabelRank",{"--"})
	elseif dailyAnswerVoApi:getNowRank()>20 then
		recentStr2 = getlocal("dailyAnswer_tab1_recentLabelRank",{"20+"})	
	end

	local recentPosWidth = 70
	if G_getCurChoseLanguage() =="de" or G_getCurChoseLanguage() =="en" then
		recentPosWidth = 110
	end

	self.recentLabelNum = GetTTFLabel(recentStr1,20)
	self.recentLabelNum:setPosition(ccp(self.bgLayer:getContentSize().width/2-recentPosWidth,85))
	self.recentLabelNum:setAnchorPoint(ccp(0,0.5))
	self.bgLayer:addChild(self.recentLabelNum)

	-- 当前排名
	self.recentLabelRank = GetTTFLabel(recentStr2,20)
	self.recentLabelRank:setPosition(ccp(self.bgLayer:getContentSize().width/2-recentPosWidth,55))
	self.recentLabelRank:setAnchorPoint(ccp(0,0.5))
	self.bgLayer:addChild(self.recentLabelRank)

	if self.answerIsEnd then
		self:endOfQuestion()		
	end

	if dailyAnswerVoApi:getDtype()==self.numberOfQuestion and self.numberOfQuestion~=0 then
		local flag = self:checkTrueOrFalse(self.numberOfQuestion)
		if dailyAnswerVoApi:getChoice()==1 then

			if flag then
				self.selectOneItem:setEnabled(false)
				self.selectTwoItem:setVisible(false)
				self.selectBg1:setVisible(true)
			else
				self.selectOneItem:setVisible(false)
				self.selectTwoItem:setEnabled(false)
				self.selectBg2:setVisible(true)
			end
		else

			if flag then
				self.selectOneItem:setVisible(false)
				self.selectTwoItem:setEnabled(false)
				self.selectBg2:setVisible(true)
			else
				self.selectOneItem:setEnabled(false)
				self.selectTwoItem:setVisible(false)
				self.selectBg1:setVisible(true)
			end
		end
		
	end


end

function dailyAnswerTab1:eventHandler1(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tv1Num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvSize.width,50)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease() 

		local flag = self:checkTrueOrFalse(self.numberOfQuestion)
		local list
		if flag then 
			list = dailyAnswerVoApi:getTrueRankList(self.numberOfQuestion)
		else
			list = dailyAnswerVoApi:getFalseRankList(self.numberOfQuestion)
		end

		local backSprie =CCSprite:createWithSpriteFrameName("LineCross.png")
         backSprie:setContentSize(CCSizeMake(self.tvSize.width, 50))
         backSprie:ignoreAnchorPointForPosition(false);
         backSprie:setAnchorPoint(ccp(0.5,0))
         cell:addChild(backSprie,1) 

         local rankSp=nil
        if tonumber(list[idx+1][3])==1 then
			rankSp=CCSprite:createWithSpriteFrameName("top1.png")
		elseif tonumber(list[idx+1][3])==2 then
			rankSp=CCSprite:createWithSpriteFrameName("top2.png")
		elseif tonumber(list[idx+1][3])==3 then
			rankSp=CCSprite:createWithSpriteFrameName("top3.png")
		end

		if rankSp~=nil then
			cell:addChild(rankSp)
			rankSp:setAnchorPoint(ccp(0,0))
			rankSp:setPosition(ccp(5,10))
			rankSp:setScale(0.45)
		else
			local rankNum = GetTTFLabel(list[idx+1][3],25)
			cell:addChild(rankNum)
			rankNum:setAnchorPoint(ccp(0,0))
			rankNum:setPosition(ccp(10,15))
		end

         local ranklabel = GetTTFLabelWrap(list[idx+1][1],25,CCSizeMake(self.tvSize.width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
         cell:addChild(ranklabel)
         ranklabel:setAnchorPoint(ccp(0,0))
         ranklabel:setPosition(ccp(50,15))
		
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function dailyAnswerTab1:eventHandler2(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tv2Num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvSize.width,50)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease() 

		local flag = self:checkTrueOrFalse(self.numberOfQuestion)
		local list
		if flag then 
			list = dailyAnswerVoApi:getFalseRankList(self.numberOfQuestion)
		else
			list = dailyAnswerVoApi:getTrueRankList(self.numberOfQuestion)
		end

		local backSprie =CCSprite:createWithSpriteFrameName("LineCross.png")
         backSprie:setContentSize(CCSizeMake(self.tvSize.width, 50))
         backSprie:ignoreAnchorPointForPosition(false);
         backSprie:setAnchorPoint(ccp(0.5,0))
         cell:addChild(backSprie,1)

         local rankSp=nil
        if tonumber(list[idx+1][3])==1 then
			rankSp=CCSprite:createWithSpriteFrameName("top1.png")
		elseif tonumber(list[idx+1][3])==2 then
			rankSp=CCSprite:createWithSpriteFrameName("top2.png")
		elseif tonumber(list[idx+1][3])==3 then
			rankSp=CCSprite:createWithSpriteFrameName("top3.png")
		end

		if rankSp~=nil then
			cell:addChild(rankSp)
			rankSp:setAnchorPoint(ccp(0,0))
			rankSp:setPosition(ccp(5,10))
			rankSp:setScale(0.45)
		else
			local rankNum = GetTTFLabel(list[idx+1][3],25)
			cell:addChild(rankNum)
			rankNum:setAnchorPoint(ccp(0,0))
			rankNum:setPosition(ccp(10,15))
		end

         local ranklabel = GetTTFLabelWrap(list[idx+1][1],25,CCSizeMake(self.tvSize.width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
         cell:addChild(ranklabel)
         ranklabel:setAnchorPoint(ccp(0,0))
         ranklabel:setPosition(ccp(50,15))
		
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function dailyAnswerTab1:checkTrueOrFalse(questionNum)
	if questionNum==0 then 
		return
	end
	local str = dailyAnswerVoApi:getAnswerLeftById(questionNum)
	if str ~=nil then
		if string.sub(str,-1,-1)=="t" then
			return true
		end
	end
	return false
end

function dailyAnswerTab1:endOfQuestion()
	if self.tv1Num~=0 then
		self.tv1Num=0
		self.tv1:reloadData()
	end
	if self.tv2Num~=0 then
		self.tv2Num=0
		self.tv2:reloadData()
	end
	if self.questionTitle~=nil then
		if self.questionTitle:getString() ~= getlocal("dailyAnswer_tab1_question_title3") then
			self.questionTitle:setString(getlocal("dailyAnswer_tab1_question_title3"))
		end
	end
	if self.desLabel~=nil then
		if self.desLabel:getString() ~= getlocal("dailyAnswer_tab1_btn_tip2") then
			self.desLabel:setString(getlocal("dailyAnswer_tab1_btn_tip2"))
		end
	end
	if self.countDownLabel~=nil then
		if self.countDownLabel:getString() ~= "∞" then
			self.countDownLabel:setString("∞")
		end
	end

	if self.animiSp1~=nil then
		self.animiSp1:setVisible(false)
	end
	if self.animiSp2~=nil then
		self.animiSp2:setVisible(false)
	end

	if self.selectBg1~=nil then
		self.selectBg1:setVisible(false)
	end

	if self.selectBg2~=nil then
		self.selectBg2:setVisible(false)
	end



	self.loadingBar:setPercentage(0)
	self.answerLabel1:setVisible(false)
	self.answerLabel2:setVisible(false)
	self.notStartLabel1:setVisible(false)
	self.notStartLabel2:setVisible(false)
	self.recentAnswer1Label:setVisible(false)
	self.recentAnswer2Label:setVisible(false)
end

function dailyAnswerTab1:runTrueAction()
	local flag = self:checkTrueOrFalse(self.numberOfQuestion)
	if flag then
		animiSp=self.animiSp1
	else
		animiSp=self.animiSp2
	end
	if animiSp==nil then
		return
	end
	if animiSp~=nil then
		animiSp:setVisible(true)
	end
	
	-- local blinkAct = CCBlink:create(4, 8)
	-- local function callBackAct()
	-- 	animiSp:setVisible(false)
	-- end
	-- local callFunc = CCCallFunc:create(callBackAct)
	-- local seqAct = CCSequence:createWithTwoActions(blinkAct,callFunc)
	-- animiSp:runAction(seqAct)
end

function dailyAnswerTab1:checkNumberOfQuestion(ts)
	local vo =dailyActivityVoApi:getActivityVo("dailychoice")
	local openTime = vo.st[1]*60*60+vo.st[2]*60
	local answerIsStart=nil
	local answerIsEnd =nil
	local startCountDownNum=nil
	local numberOfQuestion=nil
	local questionCountDownNum=nil
	local resultCountDownNum=nil
-- 
	if ts<G_getWeeTs(ts)+openTime-meiridatiCfg.lastTime then
		answerIsStart=false
		answerIsEnd = false
		startCountDownNum="∞"
		numberOfQuestion = 0
		
	end

	if ts>=G_getWeeTs(ts)+openTime-meiridatiCfg.lastTime and ts<G_getWeeTs(ts)+openTime then
		answerIsStart=false
		answerIsEnd = false

		startCountDownNum = G_getWeeTs(ts)+openTime-ts
		numberOfQuestion = 0
		
	end

	if ts>=G_getWeeTs(ts)+openTime+20*(meiridatiCfg.choiceTime+meiridatiCfg.resultTime) then
		answerIsStart=false
		answerIsEnd = true

		startCountDownNum="∞"
		numberOfQuestion = 0
		
	end

	for i=1,20 do
		if ts>=G_getWeeTs(ts)+openTime+(i-1)*(meiridatiCfg.choiceTime+meiridatiCfg.resultTime) and ts<=G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime then
			
			answerIsStart=true
			answerIsEnd = false

			questionCountDownNum = G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime-ts
			numberOfQuestion = i
			
		end

		if ts>G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime and ts<=G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+i*meiridatiCfg.resultTime then
			answerIsStart=true
			answerIsEnd = false
	
			resultCountDownNum = G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+i*meiridatiCfg.resultTime-ts
			numberOfQuestion = i
			
		end
	end
	return numberOfQuestion,questionCountDownNum,startCountDownNum,resultCountDownNum
	

end

function dailyAnswerTab1:checkStartState(ts)
	local vo =dailyActivityVoApi:getActivityVo("dailychoice")
	local openTime = vo.st[1]*60*60+vo.st[2]*60

	if ts<G_getWeeTs(ts)+openTime-meiridatiCfg.lastTime then
		self.answerIsStart=false
		self.answerIsEnd = false
		self.iscomputingResult=false
		self.startCountDownNum="∞"
		self.numberOfQuestion = 0
		return
	end

	if ts>=G_getWeeTs(ts)+openTime-meiridatiCfg.lastTime and ts<G_getWeeTs(ts)+openTime then
		self.answerIsStart=false
		self.answerIsEnd = false
		self.iscomputingResult=false
		self.startCountDownNum = G_getWeeTs(ts)+openTime-ts
		self.numberOfQuestion = 0

		
		return
	end

	if ts>=G_getWeeTs(ts)+openTime+20*(meiridatiCfg.choiceTime+meiridatiCfg.resultTime) then
		self.answerIsStart=false
		self.answerIsEnd = true
		self.iscomputingResult=false
		self.startCountDownNum="∞"
		self.numberOfQuestion = 0
		return
	end

	for i=1,20 do
		if ts>=G_getWeeTs(ts)+openTime+(i-1)*(meiridatiCfg.choiceTime+meiridatiCfg.resultTime) and ts<=G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime then
			
			self.answerIsStart=true
			self.answerIsEnd = false
			self.iscomputingResult=false
			self.questionCountDownNum = G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime-ts
			self.numberOfQuestion = i

			
			return
		end

		if ts>G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+(i-1)*meiridatiCfg.resultTime and ts<=G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+i*meiridatiCfg.resultTime then
			self.answerIsStart=true
			self.answerIsEnd = false
			self.iscomputingResult=true
			self.resultCountDownNum = G_getWeeTs(ts)+openTime+i*meiridatiCfg.choiceTime+i*meiridatiCfg.resultTime-ts
			self.numberOfQuestion = i
			self:updataSelcetItem(false)

			
			return
		end
	end
	
end

function dailyAnswerTab1:tick()	
	if self.answerIsEnd then
		if self.selectBg1~=nil then
			self.selectBg1:setVisible(false)
		end
		if self.selectBg2~=nil then
			self.selectBg2:setVisible(false)
		end
		return
	end	

	local numberOfQuestion
	local questionCountDownNum
	local startCountDownNum
	local resultCountDownNum

	numberOfQuestion,questionCountDownNum,startCountDownNum,resultCountDownNum=self:checkNumberOfQuestion(base.serverTime)

	if self.answerIsEnd and self.resultCountDownNum~=nil and self.resultCountDownNum<=1 or math.abs(numberOfQuestion-self.numberOfQuestion)>=20 or self.numberOfQuestion==21 then
		self:endOfQuestion()
		return
	end

	if  math.abs(numberOfQuestion-self.numberOfQuestion)>1 then
		self.numberOfQuestion=numberOfQuestion
		self.questionCountDownNum=questionCountDownNum
		self.startCountDownNum=startCountDownNum
		self.resultCountDownNum=resultCountDownNum
		
	end

	local quetioncha = 0
	local resultcha = 0
	local statcha = 0

	if questionCountDownNum~=nil and self.questionCountDownNum then
		if (questionCountDownNum==nil and self.questionCountDownNum>=5) or self.questionCountDownNum==nil and questionCountDownNum>=5 then
			self.numberOfQuestion=numberOfQuestion
			self.questionCountDownNum=questionCountDownNum
			self.startCountDownNum=startCountDownNum
			self.resultCountDownNum=resultCountDownNum
		elseif questionCountDownNum==nil and self.questionCountDownNum then
			quetioncha=self.questionCountDownNum
		elseif self.questionCountDownNum==nil and questionCountDownNum then
			quetioncha=questionCountDownNum
		elseif self.questionCountDownNum and questionCountDownNum and  math.abs(questionCountDownNum-self.questionCountDownNum)>=5 then
			self.numberOfQuestion=numberOfQuestion
			self.questionCountDownNum=questionCountDownNum
			self.startCountDownNum=startCountDownNum
			self.resultCountDownNum=resultCountDownNum
		end


	end

	if startCountDownNum or self.startCountDownNum then
		if ((startCountDownNum==nil or type(startCountDownNum)==string) and type(self.startCountDownNum)==number and self.startCountDownNum>=5) or ((self.startCountDownNum==nil or type(self.startCountDownNum)==string) and type(startCountDownNum)==number and startCountDownNum>=5) then
			self.numberOfQuestion=numberOfQuestion
			self.questionCountDownNum=questionCountDownNum
			self.startCountDownNum=startCountDownNum
			self.resultCountDownNum=resultCountDownNum
		elseif (startCountDownNum==nil or type(startCountDownNum)==string) and type(self.startCountDownNum)==number and self.startCountDownNum then
			statcha=self.startCountDownNum
		elseif (self.startCountDownNum==nil or type(self.startCountDownNum)==string) and type(startCountDownNum)==number and startCountDownNum then
			statcha=startCountDownNum
		elseif type(startCountDownNum)==number and type(self.startCountDownNum)==number and  math.abs(startCountDownNum-self.startCountDownNum)>=5 then
			self.numberOfQuestion=numberOfQuestion
			self.questionCountDownNum=questionCountDownNum
			self.startCountDownNum=startCountDownNum
			self.resultCountDownNum=resultCountDownNum
		end

	end

	if resultCountDownNum~=nil or  self.resultCountDownNum then
		if resultCountDownNum==nil and self.resultCountDownNum then
			resultcha=self.resultCountDownNum
		elseif self.resultCountDownNum==nil and resultCountDownNum then
			resultcha=resultCountDownNum
		elseif resultCountDownNum~=nil and self.resultCountDownNum and math.abs(resultCountDownNum-self.resultCountDownNum)>=5 then
		
			self.numberOfQuestion=numberOfQuestion
			self.questionCountDownNum=questionCountDownNum
			self.startCountDownNum=startCountDownNum
			self.resultCountDownNum=resultCountDownNum
		end		

	end

	if statcha+quetioncha+resultcha>=5 then
		self.numberOfQuestion=numberOfQuestion
		self.questionCountDownNum=questionCountDownNum
		self.startCountDownNum=startCountDownNum
		self.resultCountDownNum=resultCountDownNum
	end


	

	if self.startCountDownNum~=nil  and self.startCountDownNum>=0 then
		if self.startCountDownNum==1 or self.startCountDownNum==0 then
			self.startCountDownNum=nil
			self.questionCountDownNum=meiridatiCfg.choiceTime
			self.numberOfQuestion= self.numberOfQuestion+1
			dailyAnswerVoApi:setNumberOfQuestion(self.numberOfQuestion)
			self.questionTitle:setString(getlocal("dailyAnswer_tab1_question_title2",{self.numberOfQuestion}))
			self.desLabel:setString(tikuCfg[dailyAnswerVoApi:getQuestionById(self.numberOfQuestion)])
			self.countDownLabel:setString(self.questionCountDownNum)
			self.loadingBar:setPercentage(100)
			self.notStartLabel1:setVisible(false)
			self.notStartLabel2:setVisible(false)
			self.answerLabel1:setString(getlocal("dailyAnswer_tab1_answer1",{tikuCfg[dailyAnswerVoApi:getAnswerLeftById(self.numberOfQuestion)]}))
			self.answerLabel2:setString(getlocal("dailyAnswer_tab1_answer2",{tikuCfg[dailyAnswerVoApi:getAnswerRightById(self.numberOfQuestion)]}))
			self.startCountDownNum=nil
			self.answerIsEnd = false
			self.answerIsStart = true
			self.recentAnswer1Label:setVisible(true)
			self.recentAnswer2Label:setVisible(true)
			return
		end
		self.startCountDownNum=self.startCountDownNum-1
		if self.loadingBar~=nil then
			self.loadingBar:setPercentage(100/meiridatiCfg.lastTime*self.startCountDownNum)
		end
		if self.countDownLabel~=nil then
			self.countDownLabel:setString(self.startCountDownNum)
		end
		
	end

	if self.questionCountDownNum~=nil and self.questionCountDownNum>=0 then
		if self.questionCountDownNum==0 then
			self.resultCountDownNum = meiridatiCfg.resultTime-1
			if self.countDownLabel~=nil then
				self.countDownLabel:setString(self.resultCountDownNum)
			end
			if self.loadingBar~=nil then
				self.loadingBar:setPercentage(100)
			end
			
			self:runTrueAction()			
			self.questionCountDownNum=nil
			local function callback(fn,data)
				local ret,sData = base:checkServerData(data)
    	
		    	if ret==true then
		    		if sData.data==nil then 
		    			return        		                  
		            end
		    	end

		    	if sData.data and sData.data.meiridati and sData.data.meiridati.reward==1 then
					local jiangli = FormatItem(meiridatiCfg.choiceReward)				
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_true_tip",{jiangli[1].name,jiangli[1].num}),30)
		    		G_addPlayerAward(jiangli[1].type,jiangli[1].key,jiangli[1].id,jiangli[1].num,false,true)

		    	else
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dailyAnswer_tab1_false_tip"),30)
		    	end
		    	if self.recentLabelNum~=nil then
		    		self.recentLabelNum:setString(getlocal("dailyAnswer_tab1_recentLabelNum",{sData.data.meiridati.score}))
	    		end


	    		if sData.data.meiridati.nowRank==0 then
	    			if self.recentLabelRank then
		    			self.recentLabelRank:setString(getlocal("dailyAnswer_tab1_recentLabelRank",{"--"}))
	    			end
	    		elseif sData.data.meiridati.nowRank>20 then
	    			if self.recentLabelRank then
		    			self.recentLabelRank:setString(getlocal("dailyAnswer_tab1_recentLabelRank",{"20+"}))
	    			end
	    		else
	    			if self.recentLabelRank then
		    			self.recentLabelRank:setString(getlocal("dailyAnswer_tab1_recentLabelRank",{sData.data.meiridati.nowRank}))
	    			end
	    		end
		    		

			end
			socketHelper:dailyAnswerGetChoiceStatus(callback)
			return
		end

		if self.animiSp1~=nil then
			self.animiSp1:setVisible(false)
		end

		if self.animiSp2~=nil then
			self.animiSp2:setVisible(false)
		end

		
		self.questionCountDownNum=self.questionCountDownNum-1
		if self.loadingBar~=nil then 
			self.loadingBar:setPercentage(100/meiridatiCfg.choiceTime*self.questionCountDownNum)
		end
		if self.countDownLabel~=nil then
			self.countDownLabel:setString(self.questionCountDownNum)
		end
	end

	if self.resultCountDownNum~=nil and self.resultCountDownNum>=0 then

		if self.resultCountDownNum==1 or self.resultCountDownNum==0 then
			self.questionCountDownNum=meiridatiCfg.choiceTime
			self.numberOfQuestion= self.numberOfQuestion+1
			self:updataSelcetItem(true)
			if self.numberOfQuestion>20 then
				-- self.numberOfQuestion=0
				self.answerIsEnd = true
				self.answerIsStart = false
				self:endOfQuestion()				
				return
			end
			if self.animiSp1~=nil then
				self.animiSp1:setVisible(false)
			end
			if self.animiSp2~=nil then
				self.animiSp2:setVisible(false)
			end

			if 	self.countDownLabel~=nil then
			self.countDownLabel:setString(meiridatiCfg.choiceTime)
			end

			if self.desLabel~=nil then
				self.desLabel:setString(tikuCfg[dailyAnswerVoApi:getQuestionById(self.numberOfQuestion)])
			end
			if self.questionTitle~=nil then 
				self.questionTitle:setString(getlocal("dailyAnswer_tab1_question_title2",{self.numberOfQuestion}))
			end
			if self.loadingBar~=nil then
				self.loadingBar:setPercentage(100)
			end

			if self.answerLabel1~=nil then
				self.answerLabel1:setString(getlocal("dailyAnswer_tab1_answer1",{tikuCfg[dailyAnswerVoApi:getAnswerLeftById(self.numberOfQuestion)]}))
			end		

			if self.answerLabel2~=nil then
				self.answerLabel2:setString(getlocal("dailyAnswer_tab1_answer2",{tikuCfg[dailyAnswerVoApi:getAnswerRightById(self.numberOfQuestion)]}))
			end
			
			if self.recentAnswer1Label~=nil then
				self.recentAnswer1Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{0}))
			end

			if self.recentAnswer2Label~=nil then
				self.recentAnswer2Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{0}))
			end			
			
			dailyAnswerVoApi:setNowRank(0)
			self.resultCountDownNum=nil
			dailyAnswerVoApi:setNumberOfQuestion(self.numberOfQuestion)

			if self.selectBg1~=nil then
				self.selectBg1:setVisible(false)
			end

			if self.selectBg2~=nil then
				self.selectBg2:setVisible(false)
			end			
			
			-- dailyAnswerVoApi:clear()

			if self.tv1~=nil then
				self.tv1Num=0
				self.tv1:reloadData()
			end

			if self.tv2~=nil then
				self.tv2Num=0			
				self.tv2:reloadData()
			end	
			return
		end

		self:runTrueAction()

		if self.selectOneItem~=nil and self.selectTwoItem~=nil then
			if self.selectOneItem:isEnabled() and self.selectTwoItem:isEnabled()  then
				self:updataSelcetItem(false)				
			end
		end
		self.resultCountDownNum = self.resultCountDownNum-1
		if self.loadingBar~= nil then 
			self.loadingBar:setPercentage(100/meiridatiCfg.resultTime*self.resultCountDownNum)
		end
		if 	self.countDownLabel~=nil then
			self.countDownLabel:setString(self.resultCountDownNum)
		end
		
	end
	self:updataRecentNum()
	self:updataTv()
	
end

function dailyAnswerTab1:updataRecentNum()

	if self.numberOfQuestion==dailyAnswerVoApi:getNumberOfQuestion() and self.numberOfQuestion~=0 then
		local flag = self:checkTrueOrFalse(self.numberOfQuestion)
		if self.recentAnswer1Label~=nil then
			local str1 = self.recentAnswer1Label:getString()
		end
		if self.recentAnswer2Label~=nil then
			local str2 = self.recentAnswer2Label:getString()
		end
		

		if flag then
			if getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)}) ~= str1 and  self.recentAnswer1Label~=nil then
				self.recentAnswer1Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)}))
				
				
			end
			if getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)}) ~= str2 and self.recentAnswer2Label~=nil then
				self.recentAnswer2Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)}))
				
			end
		else
			if getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)}) ~= str2 and self.recentAnswer2Label~=nil then
				self.recentAnswer2Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getTrueAnswerNum(self.numberOfQuestion)}))
			end
			if getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)}) ~= str1 and self.recentAnswer1Label~=nil then
				self.recentAnswer1Label:setString(getlocal("dailyAnswer_tab1_recentAnswer",{dailyAnswerVoApi:getFalseAnswerNum(self.numberOfQuestion)}))
			end
		end
	end
end

function dailyAnswerTab1:updataTv()

	if self.numberOfQuestion==dailyAnswerVoApi:getNumberOfQuestion() and self.numberOfQuestion~=0 then

			local flag = self:checkTrueOrFalse(self.numberOfQuestion)
			if flag then

				self.tv1Num = SizeOfTable(dailyAnswerVoApi:getTrueRankList(self.numberOfQuestion))
				self.tv2Num = SizeOfTable(dailyAnswerVoApi:getFalseRankList(self.numberOfQuestion))
				if self.tv1~=nil then
					self.tv1:reloadData()
				end
				if self.tv2~=nil then
					self.tv2:reloadData()
				end
				
			elseif flag==false then

				self.tv1Num = SizeOfTable(dailyAnswerVoApi:getFalseRankList(self.numberOfQuestion))
				self.tv2Num = SizeOfTable(dailyAnswerVoApi:getTrueRankList(self.numberOfQuestion))
				
				if self.tv1~=nil then
					self.tv1:reloadData()
				end
				if self.tv2~=nil then
					self.tv2:reloadData()
				end
			end

		end
end

function dailyAnswerTab1:updataSelcetItem(flag)
	if self.selectOneItem~= nil then
		self.selectOneItem:setEnabled(flag)
		self.selectOneItem:setVisible(flag)
	end
	if self.selectTwoItem~=nil then 
		self.selectTwoItem:setEnabled(flag)
		self.selectTwoItem:setVisible(flag)
	end
	
end
function dailyAnswerTab1:dispose()
	self.bgLayer = nil
	self.layerNum = nil
	self.questionTitle = nil
	self.countDownLabel = nil
	self.loadingBar = nil
	self.loadingBarBg = nil
	self.recentLabelNum = nil
	self.recentLabelRank = nil
	self.answerLabel1=nil
	self.answerLabel2=nil
	self.notStartLabel1=nil
	self.notStartLabel2=nil
	self.recentAnswer1Label=nil
	self.recentAnswer2Label=nil
	self.selectBg1=nil
	self.selectBg2=nil
	self.tv1 = nil
	self.tv2 = nil
	self.tv1Num = nil
	self.tv2Num = nil
	self.answerIsStart = nil -- 游戏是否开始
	self.answerIsEnd = nil --游戏是否结束

end

