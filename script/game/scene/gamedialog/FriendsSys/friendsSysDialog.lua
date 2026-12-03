friendsSysDialog=commonDialog:new()

function friendsSysDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.rankLabel=nil
	self.nameLabel=nil
	self.levelLabel=nil
	self.valueLabel=nil
	self.labelTab={}
	self.cellHeight=56
    require "luascript/script/game/gamemodel/friends/friendMailVoApi"
    return nc
end

function friendsSysDialog:resetTab()
	self.panelLineBg:setVisible(false)
end

function friendsSysDialog:refreshTv(data)
	self.friendTb=data or friendMailVoApi:getFriendTb()
	self.tvNum = #self.friendTb
	if self.tvNum==0 then
		self.noLb:setVisible(true)
		self.noLb:setString(getlocal("noFriends"))
	end
 	self.tv:reloadData()
end

--设置对话框里的tableView
function friendsSysDialog:initTableView()

	self.friendTb = friendMailVoApi:getFriendTb()
	self.tvNum = #self.friendTb
	
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-260),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    self.noLb=GetTTFLabel(getlocal("noFriends"),G_t4)
    self.noLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(self.noLb,5)
    self.noLb:setVisible(false)
    
    if self.tvNum==0 then
        self.noLb:setVisible(true)
    end

    local function search()
       self:showSearch()
    end
    self.searchBtn = GetButtonItem6("newUI_btn5.png",search,getlocal("alliance_list_scene_search"),G_getLS(20,16))
    self.searchBtn:setPosition(self.bgLayer:getContentSize().width/2,50)
    local searchMenu=CCMenu:createWithItem(self.searchBtn)
    searchMenu:setPosition(0,0)
    searchMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(searchMenu,3)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function friendsSysDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
	   return self.tvNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,self.cellHeight)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
	
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local function cellClick1()
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
				local isMyFriend = friendMailVoApi:isMyFriend(self.friendTb[idx+1].uid)
				local function callback()
					if isMyFriend then
						local function delcallback()
							local function callback(fn,data)
			                   local ret,sData=base:checkServerData(data)
			                   if ret==true then
			                   		friendMailVoApi:delFriendByUid(self.friendTb[idx+1].uid)
			               
			                   		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("delFriendSuccess"),30)
			                   		self:refreshTv()
			                   end
			                end
			                socketHelper:friendsDel(self.friendTb[idx+1].nickname,self.friendTb[idx+1].uid,callback)
						end

						smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),delcallback,getlocal("dialog_title_prompt"),getlocal("delFriendSure"),nil,self.layerNum+1)
					else
						local function addcallback()
							local function callback(fn,data)
				                local ret,sData=base:checkServerData(data)
				                if ret==true then
				                	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addFriendSuccess"),30)
				                	local function callbackList(fn,data)
								          local ret,sData=base:checkServerData(data)
								          if ret==true then
								          		self:refreshTv()
								          end
								    end
								    socketHelper:friendsList(callbackList)
				                	self.tv:reloadData()
				                end
				            end
							socketHelper:friendsAdd(self.friendTb[idx+1].nickname,self.friendTb[idx+1].uid,callback)
						end

						smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),addcallback,getlocal("dialog_title_prompt"),getlocal("addFriendSure"),nil,self.layerNum+1)

					end
				end
				friendVoApi:showPlayerInfoSD(self.layerNum+1,self.friendTb[idx+1],callback)
				-- smallDialog:showFriendInfoSmallDialog(isMyFriend,callback,"PanelHeaderPopup.png",CCSizeMake(550,540),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_title"),self.friendTb[idx+1],self.layerNum+1)
			end
		end
		
		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rankCell2.png",CCRect(9,9,2,2),cellClick1)
		backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, self.cellHeight))
		backSprie:ignoreAnchorPointForPosition(false)
		backSprie:setAnchorPoint(ccp(0.5,0.5))
		backSprie:setPosition(self.bgLayer:getContentSize().width/2, self.cellHeight/2)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		backSprie:setVisible(idx%2==1)
		cell:addChild(backSprie,1)
		
		local height=backSprie:getContentSize().height/2
		local widthSpace=70
		
		local selfRank
		local rankData
		
		local nameStr=self.friendTb[idx+1].nickname
		local levelStr=self.friendTb[idx+1].level
		local valueStr=self.friendTb[idx+1].fc
		local rankStr = playerVoApi:getRankIconName(tonumber(self.friendTb[idx+1].rank))
		local mIcon=CCSprite:createWithSpriteFrameName(rankStr)
        mIcon:setScale(40/mIcon:getContentSize().width)
        mIcon:setAnchorPoint(ccp(0.5,0.5))
        mIcon:setPosition(ccp(widthSpace,height))
        cell:addChild(mIcon,5)
		
		local nameLabel=GetTTFLabel(nameStr,G_t6)
		nameLabel:setPosition(widthSpace+150,height)
		cell:addChild(nameLabel,2)

		local levelLabel=GetTTFLabel(getlocal("fightLevel",{levelStr}),G_t6)
		levelLabel:setPosition(widthSpace+150*2+20,height)
		cell:addChild(levelLabel,2)

		local valueLabel=GetTTFLabel(FormatNumber(tonumber(valueStr)),G_t6)
		valueLabel:setPosition(widthSpace+150*3,height)
		cell:addChild(valueLabel,2)
		

		return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function friendsSysDialog:showSearch()

	local function searchHandle(name,isNotMatch)

		if name==nil or name=="" then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("friend_enterNo"),G_textSize)
			do
				return
			end
		end
		local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                     self:refreshTv(sData.data.info)
                     if self.tvNum > 0 then
                     	self.noLb:setVisible(false)
                     else
                     	self.noLb:setVisible(true)
                     	self.noLb:setString(getlocal("friend_searchNo"))

	                 end
                end
        end

		socketHelper:friendsSearch(name,callback)
	end
	require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
    self.searchDialog=allianceSmallDialog:allianceSearchDialog("PanelHeaderPopup.png",CCSizeMake(550,500),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,5,searchHandle,1)

end



--用户处理特殊需求,没有可以不写此方法
function friendsSysDialog:doUserHandler()
	local height=self.bgLayer:getContentSize().height-125
	local widthSpace=80

	local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_rankCell1.png",CCRect(9,9,2,2),function()end)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 56))
    backSprie:setPosition(self.bgLayer:getContentSize().width/2, height)
    self.bgLayer:addChild(backSprie)

	if self.rankLabel==nil then
		self.rankLabel=GetTTFLabelWrap(getlocal("help2_t1_t3"),G_t4,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		self.rankLabel:setPosition(widthSpace-10,height)
		self.rankLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.rankLabel,1)
	end
	
	if self.nameLabel==nil then
		self.nameLabel=GetTTFLabel(getlocal("RankScene_name"),G_t4)
		self.nameLabel:setPosition(widthSpace+150-10,height)
		self.nameLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.nameLabel,1)
	end
	
	if self.levelLabel==nil then
		self.levelLabel=GetTTFLabel(getlocal("RankScene_level"),G_t4)
		self.levelLabel:setPosition(widthSpace+150*2+20-10,height)
		self.levelLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.levelLabel,1)
	end
	
	if self.valueLabel==nil then
		self.valueLabel=GetTTFLabel(getlocal("showAttackRank"),G_t4)
		self.valueLabel:setPosition(widthSpace+150*3-10,height)
		self.valueLabel:setColor(G_ColorYellowPro)
		self.bgLayer:addChild(self.valueLabel,1)
	end

end

function friendsSysDialog:dispose()
	if self.searchDialog then
		self.searchDialog:close()
	end
	self.rankLabel=nil
	self.nameLabel=nil
	self.levelLabel=nil
	self.valueLabel=nil
	self.labelTab=nil
	self.cellHeight=nil
	self=nil
end





