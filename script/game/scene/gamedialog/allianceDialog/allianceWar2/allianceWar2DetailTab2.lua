allianceWar2DetailTab2={}

function allianceWar2DetailTab2:new(cityData,type)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.layerNum=nil
	self.isToday=nil
    self.height=80
    self.pageCellNum=10
    self.cityData=cityData
	self.type=type
	return nc
end

function allianceWar2DetailTab2:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initLayer()
	self:initTableView()
	return self.bgLayer
end

function allianceWar2DetailTab2:initLayer()
	local jpgBkg=G_addSp_noPlist(self.bgLayer, "public/allianceWarNew/allianceWarNew_infoBkg.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    local sy=G_getPy(jpgBkg)-G_getH(jpgBkg)
    local cbk = G_addScale9Sp(self.bgLayer, ccp(10,sy), "allianceWarNew_rankBkg1.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,40), {anchorCcp=ccp(0,1), chilNum=1} )

	local titleTb={
			{str=getlocal("allianceWar2_detail_qualification"),posx=G_SW*0.5-200},
			{str=getlocal("allianceWar_pointRankTitle"),posx=G_SW*0.5},
			{str=getlocal("alliance_list_scene_alliance_name"),posx=G_SW*0.5+200}
		}
	for k,v in pairs(titleTb) do
		G_addWrapLb(cbk,ccp(v.posx,G_getH(cbk)*0.5), v.str, G_getLS(22,18), 150, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(182,193,204), lbType="center"})
	end

    self.tvH=sy-G_getH(cbk)-10
	
	local cityID=self.cityData.id
	local desStr=""
	-- print("allianceWar2VoApi:getStatus(cityID)",allianceWar2VoApi:getStatus(cityID))
	if allianceWar2VoApi:getStatus(cityID)<10 then
		desStr=getlocal("allianceWar2_noStart")
	elseif allianceWar2VoApi:getStatus(cityID)==12 and allianceWar2VoApi.targetCity and cityID==allianceWar2VoApi.targetCity then
        local cityCfg=allianceWar2VoApi:getCityCfgByID(cityID)
		if cityCfg and cityCfg.name then
			cityName=getlocal(cityCfg.name)
		end
		desStr=getlocal("allianceWar2_signup_end_wait",{cityName})
	elseif allianceWar2VoApi:getStatus(cityID)<20 then
		desStr=getlocal("allianceWar2_waitResult")
	else
		desStr=getlocal("allianceWar2_detail_noCorpSign")
	end

	local noCorpSignLb=GetTTFLabelWrap(desStr,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	noCorpSignLb:setAnchorPoint(ccp(0.5,0.5))
	noCorpSignLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	self.bgLayer:addChild(noCorpSignLb,1)
	-- noCorpSignLb:setColor(G_ColorRed)
	noCorpSignLb:setVisible(false)


	if allianceWar2VoApi:getStatus(cityID)<20 then
		noCorpSignLb:setVisible(true)
	end
	if SizeOfTable(self.cityData.bidList)==0 and allianceWar2VoApi:getStatus(cityID)>=20 then
		-- print("+++++++")
		noCorpSignLb:setVisible(true)
	end
	
end

function allianceWar2DetailTab2:initTableView()
    local function callback( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,self.tvH-20),nil)
    self.tv:setPosition(ccp(0,20))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(120)

end


function allianceWar2DetailTab2:eventHandler(handler,fn,idx,cel)
  	if fn=="numberOfCellsInTableView" then
  		local cityID=self.cityData.id
  		if allianceWar2VoApi:getStatus(cityID)<20 then
  			return 0
  		end
  		return (#self.cityData.bidList) or 0
  	elseif fn=="tableCellSizeForIndex" then
    	return  CCSizeMake(G_SW,self.height)
  	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellData = self.cityData.bidList[idx+1]
		local cbk = G_addScale9Sp(cell, ccp(G_SW*0.5,self.height), "allianceWarNew_rankBkg2.png", CCRect(14,14,1,1), CCSizeMake(G_SW-20,self.height-5), {anchorCcp=ccp(0.5,1), chilNum=1} )

		local desStr=""
		local color=G_ColorWhite
		if idx<2 then
			color=G_ColorBlue
			desStr=getlocal("allianceWar_enterBattle")
		else
			color=ccc3(182,193,204)
			desStr=getlocal("serverWarLocal_exam")
		end
		local contentTb={
				{str=desStr,posx=G_SW*0.5-200},
				{str=cellData.point,posx=G_SW*0.5},
				{str=cellData.name,posx=G_SW*0.5+200}
			}
		for k,v in pairs(contentTb) do
			G_addWrapLb(cbk,ccp(v.posx,G_getH(cbk)*0.5), v.str, G_getLS(22,18), 150, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(182,193,204), lbType="center", fColor=color})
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


function allianceWar2DetailTab2:refresh()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function allianceWar2DetailTab2:tick()
end

function allianceWar2DetailTab2:dispose()
end