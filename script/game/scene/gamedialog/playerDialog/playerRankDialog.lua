playerRankDialog=commonDialog:new()

function playerRankDialog:new(totalNum)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.pageList={}
	self.layerList={}
	self.pageLayer=nil
	self.totalNum=totalNum
	return nc
end

function playerRankDialog:doUserHandler()
	self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
	self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, G_VisibleSizeHeight-115))
	self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 20))
	self:initUp()
	self:initPage()
	self:initDown()
end

function playerRankDialog:initUp()
	local photoSp = GetBgIcon(playerVoApi:getRankIconName())
	photoSp:setScale(1/0.8)
	photoSp:setAnchorPoint(ccp(0,0.5))
	photoSp:setPosition(ccp(40,G_VisibleSizeHeight-160))
	self.bgLayer:addChild(photoSp)

	local playerNameLb=GetTTFLabel(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),G_t5)
	playerNameLb:setAnchorPoint(ccp(0,0.5))
	playerNameLb:setPosition(ccp(180,G_VisibleSizeHeight-130))
	self.bgLayer:addChild(playerNameLb)
	playerNameLb:setColor(G_textColor2)

	local rankNameLb = GetTTFLabel(playerVoApi:getRankName(),G_t6)
	rankNameLb:setAnchorPoint(ccp(0,0.5))
	rankNameLb:setPosition(ccp(180,G_VisibleSizeHeight-180))
	self.bgLayer:addChild(rankNameLb)

	local labelSize = nil
    if G_getCurChoseLanguage() == "ru" or G_getCurChoseLanguage() == "nl"  or G_getCurChoseLanguage() == "in" then
        labelSize=20

	elseif G_getCurChoseLanguage()=="en"  then
		labelSize=21
	elseif G_getCurChoseLanguage()=="de" then
		labelSize=22.5
		if G_VisibleSizeHeight<1136 then
			labelSize=21.5
		end
	elseif G_getCurChoseLanguage() == "fr" then
		labelSize=22.5
		if G_VisibleSizeHeight<1136 then
			labelSize=21
		end
	else
		labelSize=G_t5
	end
	local function showInfo()
		PlayEffect(audioCfg.mouseClick)
		local td=smallDialog:new()
		local tabStr = {"\n",getlocal("military_rank_desc6"),"\n",getlocal("military_rank_desc5"),"\n",getlocal("military_rank_desc4"),"\n",getlocal("military_rank_desc3"),"\n",getlocal("military_rank_desc2"),"\n",getlocal("military_rank_desc1"),"\n"}
		local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,labelSize)
		sceneGame:addChild(dialog,self.layerNum+1)
	end
	local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
	infoItem:setAnchorPoint(ccp(1,1))
	local infoBtn = CCMenu:createWithItem(infoItem)
	infoBtn:setAnchorPoint(ccp(1,1))
	infoBtn:setPosition(ccp(G_VisibleSizeWidth-35,G_VisibleSizeHeight-120))
	infoBtn:setTouchPriority(-(self.layerNum-1)*20-2)
	self.bgLayer:addChild(infoBtn,3)
end

function playerRankDialog:initPage()
	local rankTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),function () end)
	rankTitleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,50))
	rankTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-250))
	self.bgLayer:addChild(rankTitleBg)

	self.rankTitleLb=GetTTFLabel(playerVoApi:getRankName(),G_t4)
	self.rankTitleLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-250))
	self.rankTitleLb:setColor(G_subTitleColor)
	self.bgLayer:addChild(self.rankTitleLb,2)

	require "luascript/script/game/scene/gamedialog/playerDialog/playerRankDialogPage"
	require "luascript/script/config/gameconfig/rankCfg"
    local cfg=rankCfg.rank
	self.rankLength=#cfg
	self.pageHeight=0
	for i=1,self.rankLength do
		local rank=playerVoApi:getRank()-1+i
		if(rank>self.rankLength)then
			rank=rank-self.rankLength
		end
		local rankPage=playerRankDialogPage:new(rank,self.totalNum)
		local layer=rankPage:init()
		local pageHeight=rankPage.height
		self.bgLayer:addChild(layer,1)
		layer:setPosition(ccp(30,layer:getPositionY()))
		self.layerList[i]=layer
		self.pageList[i]=rankPage
		if pageHeight>self.pageHeight then
			self.pageHeight=pageHeight
		end
	end
	self.curPage=self.pageList[playerVoApi:getRank()]
	require "luascript/script/componet/pageDialog"
	self.pageLayer=pageDialog:new()
	local page=1
	local isShowBg=false
	local isShowPageBtn=true
	local function onPage(topage)
		self.curPage=self.pageList[topage]
		local rank=playerVoApi:getRank()-1+topage
		if(rank>self.rankLength)then
			rank=rank-self.rankLength
		end
		self.rankTitleLb:setString(playerVoApi:getRankName(rank))
	end
	local posY=G_VisibleSizeHeight-275-self.pageHeight/2
	local leftBtnPos=ccp(40,posY)
	local rightBtnPos=ccp(G_VisibleSizeWidth-40,posY)
	self.pageLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,page,self.layerList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos)

	local maskSpHeight=self.bgLayer:getContentSize().height-133
	for k=1,2 do
		local leftMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
		leftMaskSp:setAnchorPoint(ccp(0,0))
		leftMaskSp:setPosition(0,38)
		leftMaskSp:setScaleY(maskSpHeight/leftMaskSp:getContentSize().height)
		self.bgLayer:addChild(leftMaskSp,6)

		local rightMaskSp=CCSprite:createWithSpriteFrameName("maskBgLeftUse.png")
		rightMaskSp:setFlipX(true)
		rightMaskSp:setAnchorPoint(ccp(0,0))
		rightMaskSp:setPosition(G_VisibleSizeWidth-rightMaskSp:getContentSize().width,38)
		rightMaskSp:setScaleY(maskSpHeight/rightMaskSp:getContentSize().height)
		self.bgLayer:addChild(rightMaskSp,6)
	end
end

function playerRankDialog:initDown()
	local needSubHeight = 0
	if G_getCurChoseLanguage() =="de" then
		needSubHeight =-10
	end
	local posY=G_VisibleSizeHeight-275-self.pageHeight-25
	local rankTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),function () end)
	rankTitleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,50))
	rankTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,posY))
	self.bgLayer:addChild(rankTitleBg)

	local rankRecordLb=GetTTFLabel(getlocal("military_rank_battlePointRecord"),G_t4)
	rankRecordLb:setPosition(ccp(G_VisibleSizeWidth/2,posY))
	rankRecordLb:setColor(G_subTitleColor)
	self.bgLayer:addChild(rankRecordLb,2)

	posY=posY-25-20-13
    local pointStart = 80+30
    if G_getCurChoseLanguage()=="fr" then
       pointStart = 40
    end

	local todayPointDesc=GetTTFLabel(getlocal("military_rank_battlePointToday"),G_t6)
	todayPointDesc:setAnchorPoint(ccp(0,0.5))
	todayPointDesc:setPosition(ccp(pointStart,posY))
	self.bgLayer:addChild(todayPointDesc)
    
    local strSize=350+30
    if G_getCurChoseLanguage() == "ru" or G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() == "ar" or G_getCurChoseLanguage() == "nl" then
        strSize=550
    end

	local todayPoint=GetTTFLabel(FormatNumber(playerVoApi:getTodayRankPoint()),G_t6)
	todayPoint:setAnchorPoint(ccp(0,0.5))
	-- todayPoint:setColor(G_ColorGreen)
	todayPoint:setPosition(ccp(strSize,posY))
	self.bgLayer:addChild(todayPoint)

	posY=posY-todayPoint:getContentSize().height-10
	local totalPointDesc=GetTTFLabel(getlocal("military_rank_battlePointTotal"),G_t6)
	totalPointDesc:setAnchorPoint(ccp(0,0.5))
	totalPointDesc:setPosition(ccp(pointStart,posY))
	self.bgLayer:addChild(totalPointDesc)

	local totalPoint=GetTTFLabel(FormatNumber(playerVoApi:getRankPoint()-playerVoApi:getTodayRankPoint()),G_t6)
	totalPoint:setAnchorPoint(ccp(0,0.5))
	-- totalPoint:setColor(G_ColorGreen)
	totalPoint:setPosition(ccp(strSize,posY))
	self.bgLayer:addChild(totalPoint)

	posY=posY-totalPoint:getContentSize().height-20
	if(base.rpShop==1)then
		local myRpCoinDesc=GetTTFLabelWrap(getlocal("rpshop_ownCoin"),G_t6,CCSizeMake(220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		myRpCoinDesc:setAnchorPoint(ccp(0,0.5))
		myRpCoinDesc:setPosition(ccp(80+30,posY+needSubHeight))
		self.bgLayer:addChild(myRpCoinDesc)
	
		local myRpCoin=GetTTFLabel(FormatNumber(playerVoApi:getRpCoin()),G_t6)
		myRpCoin:setAnchorPoint(ccp(0,0.5))
		-- myRpCoin:setColor(G_ColorGreen)
		myRpCoin:setPosition(ccp(strSize,posY))
		self.bgLayer:addChild(myRpCoin)
	end
end

function playerRankDialog:dispose()

end
