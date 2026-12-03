achievementRankDialog=commonDialog:new()

function achievementRankDialog:new(tabIndex)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.showList=nil
	self.avtTotalNum = nil--个人成就总数
	self.cellHeight=200
    return nc
end

--设置对话框里的tableView
function achievementRankDialog:initTableView()	
	self.showList = achievementVoApi:getRankListByType()
    self.avtTotalNum = achievementVoApi:getAvtTotalNum(true,true)
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight - 105))
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setPosition(ccp(20,20))
    local refreshTimeLb = GetTTFLabelWrap(getlocal("achievement_rank_refreshTime"),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
    refreshTimeLb:setAnchorPoint(ccp(0.5,0.5))
    refreshTimeLb:setPosition(G_VisibleSizeWidth/2,50)
    self.bgLayer:addChild(refreshTimeLb)

	local tvPosy = 50 + refreshTimeLb:getContentSize().height/2
    if self.showList and SizeOfTable(self.showList) > 0 then
	    local function callBack(...)
	       return self:eventHandler(...)
	    end
	    local hd= LuaEventHandler:createHandler(callBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-90-tvPosy),nil)
	    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	    self.tv:setPosition(ccp(20,tvPosy))
	    self.bgLayer:addChild(self.tv)
	    self.tv:setMaxDisToBottomOrTop(120)
    else
        local noRankLb = GetTTFLabelWrap(getlocal("activity_getRich_norank"),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        noRankLb:setAnchorPoint(ccp(0.5,0.5))
        noRankLb:setPosition(G_VisibleSizeWidth/2,tvPosy+(self.bgLayer:getContentSize().height-90-tvPosy)/2)
        self.bgLayer:addChild(noRankLb)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function achievementRankDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
	    local num = 0
	    if self.showList then
	   	    num = SizeOfTable(self.showList)
	   	end
	    return num
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,self.cellHeight)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width-40
    	local listData = self.showList[idx+1]
    	local theUid = listData.uid or 0
    	local pic = listData.pic or 1
    	local pic2 = nil
    	if listData.apic or listData.bpic then
    		pic2 = {listData.bpic,listData.apic}
    	end
    	local rank = listData.cRank
    	local nameStr = listData.nickname or ""
    	local num = listData.num or 0
    	local likenum = listData.likenum or 0
    	local idLikeed = (listData.like and listData.like == 1) and true or false
    	local timeStr = G_getDateStr(listData.time,true,true) or ""
        

        --排名
        local rankSp
        if tonumber(rank)==1 then
          rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rank)==2 then
          rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rank)==3 then
          rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setAnchorPoint(ccp(0.5,0.5))
            rankSp:setPosition(40,self.cellHeight/2)
            cell:addChild(rankSp,2)
        else
    		local rankLabel=GetTTFLabel(rank,G_t5)
    		rankLabel:setAnchorPoint(ccp(0.5,0.5))
    		rankLabel:setPosition(40,self.cellHeight/2)
    		cell:addChild(rankLabel,2)
        end

        --玩家头像
		local playerIcon = playerVoApi:getPlayerPhotoSpGroup(pic,pic2,"playerPhoto_defaultBox.png",nil,theUid,nil)
		playerIcon:setPosition(ccp(135,self.cellHeight/2))
		playerIcon:setScale(0.6)
		cell:addChild(playerIcon)
        
        local nameLabel=GetTTFLabel(nameStr,G_t4)
		nameLabel:setAnchorPoint(ccp(0,1))
		nameLabel:setPosition(200,self.cellHeight/2 + 60)
		cell:addChild(nameLabel)

		local numLabel=GetTTFLabel(getlocal("achievement_finished_percent",{num,self.avtTotalNum}),G_t5)
		numLabel:setAnchorPoint(ccp(0,0.5))
		numLabel:setPosition(200,self.cellHeight/2)
		cell:addChild(numLabel)

		local timeLabel=GetTTFLabel(timeStr,G_t6)
		timeLabel:setAnchorPoint(ccp(0,0))
		timeLabel:setPosition(200,self.cellHeight/2 - 60)
		cell:addChild(timeLabel)

		--玩家成就点赞数
        local likeLb=GetTTFLabel(tostring(likenum),G_t6)
        likeLb:setAnchorPoint(ccp(0.5,1))
        likeLb:setPosition(self.bgLayer:getContentSize().width-220,self.cellHeight/2-30)
        cell:addChild(likeLb)


        local posx,posy = self.bgLayer:getContentSize().width-220,self.cellHeight/2
        local likeIconForAc = CCSprite:createWithSpriteFrameName("avt_like1.png")
        cell:addChild(likeIconForAc)
        likeIconForAc:setPosition(ccp(posx,posy))

        
        local likeLbForAc = GetTTFLabel("+1",G_t6)
        likeLbForAc:setAnchorPoint(ccp(0,0.5))
        likeLbForAc:setPosition(ccp(55,likeIconForAc:getContentSize().height/2))
        likeIconForAc:addChild(likeLbForAc)

        likeIconForAc:setOpacity(0)
        likeLbForAc:setOpacity(0)

		--点赞按钮
        local function likeHandler()
        	if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	        	if theUid > 0 then
	        		local function callback()
                        if self and likeIconForAc and likeLbForAc then
                            likeIconForAc:setOpacity(255)
                            likeLbForAc:setOpacity(255)
                            if idLikeed == false then
                                likeLbForAc:setString("+1")
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_like1.png")
                                likeIconForAc:setDisplayFrame(frame)
                            else
                                likeLbForAc:setString("-1")
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_like2.png")
                                likeIconForAc:setDisplayFrame(frame)
                            end

                            local function resetPosAndOpacity()
                                if self then
                                    likeIconForAc:stopAllActions()
                                    likeIconForAc:setOpacity(0)
                                    likeLbForAc:setOpacity(0)
                                    likeIconForAc:setPosition(ccp(posx,posy))
                                    self.showList = achievementVoApi:getRankListByType()
                                    if self.tv then
                                        local recordPoint = self.tv:getRecordPoint()
                                        self.tv:reloadData()
                                        self.tv:recoverToRecordPoint(recordPoint)
                                    end
                                end
                            end

                            local moveTo=CCMoveTo:create(0.5,ccp(posx,posy+100))
                            local fadeIn=CCFadeTo:create(0.5,0)
                            local resetFun = CCCallFunc:create(resetPosAndOpacity)
                            local carray=CCArray:create()
                            carray:addObject(moveTo)
                            carray:addObject(fadeIn)
                            local spawn=CCSpawn:create(carray)
                            local seq=CCSequence:createWithTwoActions(spawn,resetFun)
                            likeIconForAc:runAction(seq)
                        end
	        		end
		            achievementVoApi:doLike(theUid,idLikeed,callback)
		        end
		    end
        end
        local priority=-(self.layerNum-1)*20-2
        local likeBtn
        if idLikeed == true then
        	likeBtn = GetButtonItem6("avt_like1.png",likeHandler)
        else
        	likeBtn = GetButtonItem6("avt_like2.png",likeHandler)
        end
        local likeMenu = CCMenu:createWithItem(likeBtn)
        likeMenu:setTouchPriority(priority)
        likeMenu:setPosition(ccp(self.bgLayer:getContentSize().width-220,self.cellHeight/2))
        cell:addChild(likeMenu)
        --查看
        local function viewHandler()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                self:showPlayerInfo(listData)
            end
        end
        G_createBotton(cell,ccp(self.bgLayer:getContentSize().width-110,self.cellHeight/2),{getlocal("alliance_list_check_info"),},"BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",viewHandler,0.8,priority)
	    
	    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
	    lineSp:setScaleX(cellWidth/lineSp:getContentSize().width)
	    lineSp:setPosition(ccp(cellWidth/2,0))
	    cell:addChild(lineSp)

		return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function achievementRankDialog:showPlayerInfo(playerData)
	require "luascript/script/game/gamemodel/friends/friendMailVoApi"
	local isMyFriend = friendMailVoApi:isMyFriend(tostring(playerData.uid))
	local function callback()
		if isMyFriend then
			local function delcallback()
				local function callback(fn,data)
                   local ret,sData=base:checkServerData(data)
                   if ret==true then
                   	    friendMailVoApi:delFriendByUid(tostring(playerData.uid))
                   		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("delFriendSuccess"),30)
                   end
                end
                socketHelper:friendsDel(playerData.nickname,playerData.uid,callback)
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
					          end
					     end
					     socketHelper:friendsList(callbackList)
	                end
	            end
				socketHelper:friendsAdd(playerData.nickname,playerData.uid,callback)
			end

			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),addcallback,getlocal("dialog_title_prompt"),getlocal("addFriendSure"),nil,self.layerNum+1)

		end
	end
    friendVoApi:showPlayerInfoSD(self.layerNum+1,playerData,callback)
	-- smallDialog:showFriendInfoSmallDialog(isMyFriend,callback,"PanelHeaderPopup.png",CCSizeMake(550,540),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_title"),playerData,self.layerNum+1)
end

--用户处理特殊需求,没有可以不写此方法
function achievementRankDialog:doUserHandler()
end

function achievementRankDialog:dispose()
	self.showList=nil
	self.avtTotalNum = nil--个人成就总数
	self.cellHeight=nil
	self=nil
end





