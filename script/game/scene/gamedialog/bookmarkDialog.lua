bookmarkDialog=commonDialog:new()

function bookmarkDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	-- self.btnTab={}
    self.recordMarkTab={}
	self.noBookmarksLabel=nil

	G_ap("public/acNewUI")
    return nc
end

--设置或修改每个Tab页签
function bookmarkDialog:resetTab()
	local height=G_VisibleSizeHeight - 130
	local textHeight=height-50
    local tabBtn=CCMenu:create()
    local tabIndex=0
    local tabBtnItem
	for i=1,4 do
	    local textLabel=GetTTFLabelWrap("",G_t4,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        if i==1 then
            tabBtnItem = CCMenuItemImage:create("ui2022_colletTab_41.png", "ui2022_colletTab_42.png","ui2022_colletTab_42.png")
			tabBtnItem:setPosition(self.bgSize.width/5*1-20,height)
			textLabel:setString(getlocal("bookmarksAll"))
			textLabel:setPosition(self.bgSize.width/5*1-20,textHeight)
        elseif i==2 then
            tabBtnItem = CCMenuItemImage:create("ui2022_colletTab_11.png", "ui2022_colletTab_12.png","ui2022_colletTab_12.png")
			tabBtnItem:setPosition(self.bgSize.width/5*2-10,height)
			textLabel:setString(getlocal("bookmarksResource"))
			textLabel:setPosition(self.bgSize.width/5*2-10,textHeight)
		elseif i==3 then
            local btnStr="ui2022_colletTab_21.png"
            local btnDownStr="ui2022_colletTab_22.png"
            if G_getBHVersion()==2 then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
                btnStr="worldBtnEnemy_banhao.png"
                btnDownStr="worldBtnEnemy_Down_banhao.png"
            end
			tabBtnItem = CCMenuItemImage:create(btnStr,btnDownStr,btnDownStr)
			tabBtnItem:setPosition(self.bgSize.width/5*3+10,height)
			textLabel:setString(getlocal("bookmarksEnemy"))
			textLabel:setPosition(self.bgSize.width/5*3+10,textHeight)
		elseif i==4 then
			tabBtnItem = CCMenuItemImage:create("ui2022_colletTab_31.png", "ui2022_colletTab_32.png","ui2022_colletTab_32.png")
			tabBtnItem:setPosition(self.bgSize.width/5*4+20,height)
			textLabel:setString(getlocal("bookmarksFriend"))
			textLabel:setPosition(self.bgSize.width/5*4+20,textHeight)
        end
        textLabel:setColor(G_ColorWhite)
		self.bgLayer:addChild(textLabel)
		
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
	    local function tabClick(idx)
	        return self:tabClick(idx)
	    end
        tabBtnItem:registerScriptTapHandler(tabClick)
		
        if tabIndex==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end

        self.allTabs[i]=tabBtnItem
        tabBtn:addChild(tabBtnItem)
        tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        tabBtnItem:setTag(tabIndex)
        tabIndex=tabIndex+1
	end
    tabBtn:setPosition(0,0)
   	self.bgLayer:addChild(tabBtn,10)
    
    
end

--设置对话框里的tableView
function bookmarkDialog:initTableView()
	self.panelLineBg:setVisible(false)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=0})
	
	self.cellHeight = 134
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-205),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
    
    local tab=bookmarkVoApi:getAllBookmark()
    for k,v in pairs(tab) do
        local i1=v.id
        local i2={v.type[1],v.type[2],v.type[3]}
        local i3=v.name
        local i4=v.x
        local i5=v.y
        self.recordMarkTab[k]={i1,i2,i3,i4,i5}
    end
	
	self:doUserHandler()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function bookmarkDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=bookmarkVoApi:getBookmarkNum(self.selectedTabIndex)
		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(G_VisibleSizeWidth,self.cellHeight)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		
		local bookmarks=bookmarkVoApi:getBookmarkByType(self.selectedTabIndex)
		local bookmarkVo=bookmarks[idx+1]
		
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-18, self.cellHeight-4))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0.5,0.5))
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setPosition(G_VisibleSizeWidth/2, self.cellHeight/2)
		cell:addChild(backSprie,1)
		
		local function operateHandler(tag,object)
			if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
			PlayEffect(audioCfg.mouseClick)
			if self.tv and self:checkCanRefresh() == true and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if tag==101 then
					worldScene:focus(bookmarkVo.x,bookmarkVo.y)
					self:close(false)
				elseif tag==102 then
	                local function touchDelete()
	                     local function serverRemove(fn,data)
	                          if base:checkServerData(data)==true then
	                            self.tv:reloadData()
	                            self:doUserHandler()
	                          end
	                    end
	                    socketHelper:removeBookmark(bookmarkVo.id,serverRemove)
	                end
	                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchDelete,getlocal("dialog_title_prompt"),getlocal("collect_scene_delete_prompt",{bookmarkVo.name,bookmarkVo.x,bookmarkVo.y}),nil,4)
				elseif tag==103 then
					bookmarkVoApi:changeType(bookmarkVo.x,bookmarkVo.y,1)
				elseif tag==104 then
					bookmarkVoApi:changeType(bookmarkVo.x,bookmarkVo.y,2)
				elseif tag==105 then
					bookmarkVoApi:changeType(bookmarkVo.x,bookmarkVo.y,3)
				end
			end
		end		
	    local searchBtn=GetButtonItem6("newUI_goto.png",operateHandler)
	    searchBtn:setPosition(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2)
	    searchBtn:setScale(1.5)
		
	    local deleteBtn=GetButtonItem6("ui2022_deleteBtn.png",operateHandler)
	    deleteBtn:setPosition(backSprie:getContentSize().width-searchBtn:getContentSize().width/2,backSprie:getContentSize().height-45)

		-- self.btnTab[idx]={}
	    local tabBtn=CCMenu:create()
		for i=1,3 do
			local height=35
			local tabBtnItem
	        if i==1 then
				local collectionSp1 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_11.png")
		        local collectionSp2 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_11.png")
		        local collectionItemSp = CCMenuItemSprite:create(collectionSp1,collectionSp2)
				local selectSp3 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_12.png")
				local selectSp4 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_12.png")
				local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
		        tabBtnItem = CCMenuItemToggle:create(collectionItemSp)
				tabBtnItem:addSubItem(menuItemSp2)
				tabBtnItem:setPosition(20,height)
			elseif i==2 then
                local collectionStr1="ui2022_colletFlag_21.png"
                local collectionStr2="ui2022_colletFlag_22.png"
                if G_getBHVersion()==2 then
                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
                    collectionStr1="worldBtnEnemy_banhao.png"
                    collectionStr2="worldBtnEnemy_Down_banhao.png"
                end
				local collectionSp1 = CCSprite:createWithSpriteFrameName(collectionStr1)
		        local collectionSp2 = CCSprite:createWithSpriteFrameName(collectionStr1)
		        local collectionItemSp = CCMenuItemSprite:create(collectionSp1,collectionSp2)
				local selectSp3 = CCSprite:createWithSpriteFrameName(collectionStr2)
				local selectSp4 = CCSprite:createWithSpriteFrameName(collectionStr2)
				local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
		        tabBtnItem = CCMenuItemToggle:create(collectionItemSp)
				tabBtnItem:addSubItem(menuItemSp2)
				tabBtnItem:setPosition(140,height)
			elseif i==3 then
				local collectionSp1 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_31.png")
		        local collectionSp2 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_31.png")
		        local collectionItemSp = CCMenuItemSprite:create(collectionSp1,collectionSp2)
				local selectSp3 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_32.png")
				local selectSp4 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_32.png")
				local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
		        tabBtnItem = CCMenuItemToggle:create(collectionItemSp)
				tabBtnItem:addSubItem(menuItemSp2)
				tabBtnItem:setPosition(260,height)
	        end
	        tabBtnItem:setAnchorPoint(CCPointMake(0,0.5))
	        tabBtnItem:registerScriptTapHandler(operateHandler)
			
			if bookmarkVoApi:isBookmark(bookmarkVo.x,bookmarkVo.y,i) then
				tabBtnItem:setSelectedIndex(1)
			else
				tabBtnItem:setSelectedIndex(0)
			end
	        tabBtn:addChild(tabBtnItem)
	        tabBtnItem:setTag(102+i)
			-- table.insert(self.btnTab[idx],102+i,tabBtnItem)
		end
		tabBtn:setPosition(0,0)
		tabBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		backSprie:addChild(tabBtn,2)

		tabBtn:addChild(searchBtn)
		tabBtn:addChild(deleteBtn)
		searchBtn:setTag(101)
		deleteBtn:setTag(102)
	   	
		local function tthandler()
		end
		local bookmarkBox=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg14.png",CCRect(15,15,2,2),tthandler)
		bookmarkBox:setContentSize(CCSizeMake(310,40))
		bookmarkBox:ignoreAnchorPointForPosition(false)
		bookmarkBox:setAnchorPoint(ccp(0,1))
		bookmarkBox:setIsSallow(false)
		bookmarkBox:setTouchPriority(-(self.layerNum-1)*20-3)
		bookmarkBox:setPosition(ccp(15,backSprie:getContentSize().height-15))
		backSprie:addChild(bookmarkBox,1)

		local writeIcon = CCSprite:createWithSpriteFrameName("ui2022_modifyFlag.png")
      	writeIcon:setPosition(390,bookmarkBox:getPositionY()-bookmarkBox:getContentSize().height/2)
		backSprie:addChild(writeIcon,2)

		deleteBtn:setPosition(writeIcon:getPositionX()+writeIcon:getContentSize().width/2+50,writeIcon:getPositionY())

		local function callBackBookmarkHandler(fn,eB,str)
			if str==nil then
				bookmarkVoApi:changeText(bookmarkVo.x,bookmarkVo.y,"")
			else
				bookmarkVoApi:changeText(bookmarkVo.x,bookmarkVo.y,str)
			end
		end
		
	    local bookmarkLabel=GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(bookmarkBox:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		bookmarkLabel:setAnchorPoint(ccp(0,0.5))
	    bookmarkLabel:setPosition(ccp(10,bookmarkBox:getContentSize().height/2))
		if bookmarkVo.name==nil then
			bookmarkLabel:setString("")
		else
			bookmarkLabel:setString(bookmarkVo.name)
		end
		
		local customEditBox=customEditBox:new()
		local length=40
		local function clickCallback()
            if self and self.tv then
                return self.tv:getIsScrolled()
            else
                return false
            end
		end
		customEditBox:init(bookmarkBox,bookmarkLabel,"newUI_bkg14.png",CCSizeMake(bookmarkBox:getContentSize().width,bookmarkBox:getContentSize().height),-(self.layerNum-1)*20-3,length,callBackBookmarkHandler,nil,nil,true,clickCallback)
		
		local posSp = CCSprite:createWithSpriteFrameName("ui2022_posFlag.png")
		posSp:setPosition(390,30)
		backSprie:addChild(posSp)

		local placeLb=GetTTFLabel(getlocal("city_info_coordinate_style",{bookmarkVo.x,bookmarkVo.y}),G_t4)
	    placeLb:setAnchorPoint(ccp(0,0.5))
	    placeLb:setPosition(posSp:getPositionX()+posSp:getContentSize().width/2+10,posSp:getPositionY())
	    placeLb:setColor(G_ColorWhite)
	    backSprie:addChild(placeLb,1)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    end
end

--点击tab页签 idx:索引
function bookmarkDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self.tv:reloadData()
            self:doUserHandler()
        else
            v:setEnabled(true)
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function bookmarkDialog:doUserHandler()
	if self.noBookmarksLabel==nil then
	    self.noBookmarksLabel=GetTTFLabel(getlocal("noBookmarks"),30)
		self.noBookmarksLabel:setAnchorPoint(ccp(0.5,0.5))
	    self.noBookmarksLabel:setPosition(ccp(self.panelLineBg:getContentSize().width/2,self.panelLineBg:getContentSize().height/2+100))
		self.bgLayer:addChild(self.noBookmarksLabel,1)
		self.noBookmarksLabel:setColor(G_ColorGray)
	end
	local bookmarksNum=bookmarkVoApi:getBookmarkNum(self.selectedTabIndex)
	if bookmarksNum>0 then
		self.noBookmarksLabel:setVisible(false)
	else
		self.noBookmarksLabel:setVisible(true)
	end
end

function bookmarkDialog:realCloseSend()
    

end

function bookmarkDialog:doSendOnClose()
    local isSend=false
     local tab=bookmarkVoApi:getAllBookmark()
    local tabBook={}
    for k,v in pairs(tab) do
        if v.name~=self.recordMarkTab[k][3] or v.type[1]~=self.recordMarkTab[k][2][1] or v.type[2]~=self.recordMarkTab[k][2][2] or v.type[3]~=self.recordMarkTab[k][2][3] then
            do
                tabBook[k]=v  
                isSend=true              
            end
        end
    end
    local tabMarkUp={}
    for k,v in pairs(tabBook) do
        local hasEmjoy=G_checkEmjoy(v.name)
        if hasEmjoy==false then
        	isSend=false
            do return end
        end
        local mark={}
        local mid="m"..v.id
        tabMarkUp[mid]={v.name,v.x,v.y,v.type}
    end
    if isSend==true then
        local function serverUpgrade(fn,data)
              --local retTb=OBJDEF:decode(data)

              if base:checkServerData(data)==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("collect_scene_save_ok"),28)
              else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("collect_scene_save_fail"),28)

              end
        end
        socketHelper:updateBookmark(tabMarkUp,serverUpgrade)
    end

end

function bookmarkDialog:dispose()
	self.noBookmarksLabel=nil
	-- self.btnTab={}
	self=nil
	G_rp("public/acNewUI")
end








