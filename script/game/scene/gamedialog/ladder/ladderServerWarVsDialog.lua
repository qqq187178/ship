ladderServerWarVsDialog=commonDialog:new()

function ladderServerWarVsDialog:new(warId,warIndex)
    local  nc = {}
    setmetatable(nc,self)
    self.__index=self
    
    nc.warId=warId--跨服战id
    nc.warIndex=warIndex--跨服战索引
    nc.vsList=nil--对战表
    nc.rowServerNum=3--一行显示几个服务器名称
    
    return nc
end

--初始化对话框面板
function ladderServerWarVsDialog:initTableView()

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-100-100))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))

	local bgW = self.bgLayer:getContentSize().width
	local bgH = self.bgLayer:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(self.panelLineBg:getPositionX(),self.panelLineBg:getPositionY()-8))
    self.bgLayer:addChild(topBg)

    local list=ladderVoApi:getAllServerWarList()
    local titalStr = ""
    local startTimeStr = ""
    local stateStr = ""
    local iconPic = ""
    local stateColor
    if self.warIndex and list and list[self.warIndex] then
    	titalStr=list[self.warIndex].title
    	stateStr=list[self.warIndex].vsState
    	startTimeStr=getlocal("serverWarLocal_beginTime",{list[self.warIndex].stStr})
    	iconPic=list[self.warIndex].iconPic
        stateColor=list[self.warIndex].stateColor
    end

    local startTimeLb=GetTTFLabelWrap(startTimeStr,22,CCSizeMake(bgW-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    startTimeLb:setPosition(ccp(50,bgH-125))
    startTimeLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(startTimeLb)
    local flagNameLb=GetTTFLabel(getlocal("state").."：",22)
    flagNameLb:setPosition(ccp(startTimeLb:getPositionX(),startTimeLb:getPositionY()-startTimeLb:getContentSize().height-5))
    flagNameLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(flagNameLb)
    local stateLb=GetTTFLabelWrap(stateStr,22,CCSizeMake(bgW-250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    stateLb:setPosition(ccp(startTimeLb:getPositionX()+flagNameLb:getContentSize().width,flagNameLb:getPositionY()))
    stateLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(stateLb)
    if stateColor then
        stateLb:setColor(stateColor)
    end

    local infoFontLb=GetTTFLabel(getlocal("ladder_func_info"),22)
    infoFontLb:setPosition(ccp(startTimeLb:getPositionX(),flagNameLb:getPositionY()-flagNameLb:getContentSize().height-5))
    infoFontLb:setAnchorPoint(ccp(0,0.5))
    infoFontLb:setColor(ccc3(140,221,255))
    self.bgLayer:addChild(infoFontLb)

    local infoTb = nil
    if tonumber(self.warId)==1 then
        local str4 = getlocal("serverwar_info1")
        local str3 = getlocal("serverwar_info2")
        local str2 = getlocal("serverwar_info3")
        local str1 = getlocal("serverwar_info4")
        infoTb = {str4,str3,str2,str1}
    elseif tonumber(self.warId)==2 then
        local str5 = getlocal("serverwarteam_info1")
        local str4 = getlocal("serverwarteam_info2")
        local str3 = getlocal("serverwarteam_info3")
        local str2 = getlocal("serverwarteam_info4")
        local str1 = getlocal("serverwarteam_info5")
        infoTb = {str5,str4,str3,str2,str1}
    elseif tonumber(self.warId)==3 then
        local str3 = getlocal("world_war_outtip1")
        local str2 = getlocal("world_war_outtip2")
        local str1 = getlocal("world_war_outtip3")
        infoTb = {str3,str2,str1}
    elseif tonumber(self.warId)==5 then
        local str3 = getlocal("serverWarLocal_info1")
        local str2 = getlocal("serverWarLocal_info2")
        local str1 = getlocal("serverWarLocal_info3")
        infoTb = {str3,str2,str1}
    end
    local infoLb
    local desTv,desLabel = G_LabelTableView(CCSizeMake(bgW-190,175),infoTb,22,kCCTextAlignmentLeft)
    desTv:setPosition(ccp(infoFontLb:getPositionX()+infoFontLb:getContentSize().width,topBg:getPositionY()-topBg:getContentSize().height+10))
    desTv:setAnchorPoint(ccp(0,0))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(desTv)

    local tvBgSp=CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    tvBgSp:setPosition(ccp(bgW/2,topBg:getPositionY()-topBg:getContentSize().height-5))
    tvBgSp:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(tvBgSp)

    local subTitleLb=GetTTFLabelWrap(getlocal("vsServerName"),22,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    subTitleLb:setPosition(getCenterPoint(tvBgSp))
    tvBgSp:addChild(subTitleLb)

    self:getData()
    -- self.vsList = { {1,2,3,4},{1,2,3,4},{1,2,3,4},{1,2,3,4} }
    
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight = topBg:getPositionY()-topBg:getContentSize().height-tvBgSp:getContentSize().height-10-110
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,110))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(10)

    if self.vsList==nil or SizeOfTable(self.vsList)<=0 then
        local noDataDescLb=GetTTFLabelWrap(getlocal("ladder_hof_desc1"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noDataDescLb:setPosition(ccp(G_VisibleSizeWidth/2,tvHeight/2+110))
        self.bgLayer:addChild(noDataDescLb)
        noDataDescLb:setColor(G_ColorGray)
    end

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function ladderServerWarVsDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.vsList==nil then
            return 0
        end
        local listNum = SizeOfTable(self.vsList)
        return listNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self["cellH"..(idx+1)]==nil then
            local list = self.vsList
            if list and list[idx+1] then
                local itemList = list[idx+1]
                local temCellH=math.floor((SizeOfTable(itemList)-1)/self.rowServerNum)*60+130
                self["cellH"..(idx+1)]=temCellH
            end
        end
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self["cellH"..(idx+1)])
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellW = self.bgLayer:getContentSize().width-40
        local cellH = self["cellH"..(idx+1)]-5
        local list = self.vsList
        if list and list[idx+1] then    

            local titleBg = CCSprite:createWithSpriteFrameName("ladder_detail_title.png")
            titleBg:setAnchorPoint(ccp(0,0.5))
            titleBg:setPosition(ccp(30,cellH-20))
            cell:addChild(titleBg)

            local itemList = list[idx+1]
			local teamNameLb=GetTTFLabelWrap(getlocal("vsteamName",{idx+1}),22,CCSizeMake(cellW-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
		    teamNameLb:setPosition(ccp(50,cellH-20))
		    teamNameLb:setAnchorPoint(ccp(0,0.5))
            teamNameLb:setColor(ccc3(205,253,255))
		    cell:addChild(teamNameLb)

		    local index = 1
		    for k,v in pairs(itemList) do
		    	local lbW = 170
		    	local lbX = (index-1)%self.rowServerNum*(lbW+8)+lbW/2+45
		    	local lbY = cellH-math.floor((index-1)/self.rowServerNum)*65-80
		    	local serverName = GetServerNameByID(v)
		    	local serverNameLb=GetTTFLabelWrap(serverName,20,CCSizeMake(lbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			    serverNameLb:setPosition(ccp(lbX,lbY))
			    serverNameLb:setAnchorPoint(ccp(0.5,0.5))
                serverNameLb:setColor(ccc3(140,221,255))
			    cell:addChild(serverNameLb,2)
		    	local serverNameBg = LuaCCScale9Sprite:createWithSpriteFrameName("ServerTxtBtn.png",CCRect(42, 26, 10, 10),function ( ... ) end)
		    	serverNameBg:setContentSize(CCSizeMake(lbW,55))
		    	serverNameBg:setPosition(ccp(lbX,lbY))
		    	cell:addChild(serverNameBg,1)
		    	index=index+1
		    end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
           
    elseif fn=="ccScrollEnable" then

    end
end

function ladderServerWarVsDialog:getData()
    self.vsList=ladderVoApi:getServerWarVsListByIndex(self.warId)
end

function ladderServerWarVsDialog:dispose()
    self.vsList=nil--对战表
    self = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhoto_titleBg.png")
end