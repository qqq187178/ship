-- 将领装备探索的Tab
heroEquipExploreTab={}

function heroEquipExploreTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil
	-- 小关卡地图layer
	self.heroEquipExploreDialog=nil
	-- 存储图片名，用于释放资源
	self.picNameDispose={}

	return nc
end



function heroEquipExploreTab:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self:initTableView()

	return self.bgLayer
end

--设置对话框里的tableView
function heroEquipExploreTab:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height-10),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(0,0))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroEquipExploreTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return heroEquipChallengeVoApi:getShowMaxPointNum()
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,184)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        
        local index = heroEquipChallengeVoApi:getShowMaxPointNum() - idx
		local flag,msgStr = heroEquipChallengeVoApi:getChapterFlag(index)
	    local function clickBgHandler(object,fn,tag)
	        if flag>1 then
	            return
	        end
	        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
	            if G_checkClickEnable()==false then
	                do return end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            local function callBack2( ... )
	                self.heroEquipExploreDialog = heroEquipChallengeVoApi:openExplorePointDialog(tag,self,self.layerNum+1)
	                -- 加入到刷新队列，逐帧刷新
					table.insert(base.allNeedRefreshDialogs,8089,self.heroEquipExploreDialog)
	            end
	            local function callBack3( ... )
	                if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
	                    local function callbackHandler5(fn,data)
	                        local ret,sData=base:checkServerData(data)
	                        if ret==true then
	                            if sData and sData.data and sData.data.hchallenge then
	                                heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
	                            end
	                            callBack2()
	                        end
	                    end
	                    local minpid,maxpid=heroEquipChallengeVoApi:getMinAndMaxPid(tag)
	                    socketHelper:getEquipExploreList(minpid,maxpid,callbackHandler5)
	                else
	                    callBack2()
	                end
	            end
	            
	            local tembgSp = tolua.cast(cell:getChildByTag(tag),"LuaCCScale9Sprite")
	            if tembgSp then
	                local function callBack4()
	                    callBack3()
	                end
	                local callFunc=CCCallFunc:create(callBack4)

	                local scaleTo1=CCScaleTo:create(0.1,0.95,0.95)
	                local scaleTo2=CCScaleTo:create(0.1,1,1)

	                local acArr=CCArray:create()
	                acArr:addObject(scaleTo1)
	                acArr:addObject(scaleTo2)
	                acArr:addObject(callFunc)

	                local seq=CCSequence:create(acArr)
	                tembgSp:runAction(seq)
	            end
	        end
	    end
	    local picIndex = index * 3
	    local pic = "boatImage/story/eliteChapter/elite_chapter_"..picIndex..".jpg"
	    table.insert(self.picNameDispose,index,pic)
	    local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop.png",CCRect(20, 20, 10, 10),clickBgHandler)
	    bgSp:setContentSize(CCSizeMake(610,155))
	    bgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,75))
	    bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
	    bgSp:setOpacity(0)
	    cell:addChild(bgSp)
	    bgSp:setTag(index)
	    
	    local chapterSp
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    if flag==0 or flag==1 then
	        chapterSp=CCSprite:create(pic)
	    else
	        chapterSp=GraySprite:create(pic)
	    end
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    bgSp:addChild(chapterSp)
	    chapterSp:setPosition(bgSp:getContentSize().width/2,92)

	    -- 空方法
		local function nilFunc()
        end
		-- 章节名称的黑色背景条
		local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("story_black.png",CCRect(1,1,1,1),nilFunc)
		titleBg:setContentSize(CCSizeMake(chapterSp:getContentSize().width,40))
		titleBg:setAnchorPoint(ccp(0,0))
		titleBg:setPosition(ccp(0,0))
		chapterSp:addChild(titleBg,1)

		local fontSize = 28
		if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
			fontSize = 22
		end
		-- 章节名称
		local chapterName = heroEquipChallengeVoApi:getLocalChaperName(index)
		local nameLb = GetTTFLabel(chapterName,G_t4)
		nameLb:setAnchorPoint(ccp(0,0))
		nameLb:setPosition(10,2+5)
		chapterSp:addChild(nameLb,1)
		-- nameLb:setColor(G_subTitleColor)

		-- 已有星星的label
		local starHaved = heroEquipChallengeVoApi:getCurStarNum(index) or 0
		local starNum = heroEquipChallengeVoApi:getMaxStarNum(index)
		local starLbl = GetTTFLabel(starHaved.."/"..starNum,G_subTitleSize)
		starLbl:setAnchorPoint(ccp(1,0))
		starLbl:setPosition(chapterSp:getContentSize().width-20,2+5)
		if starHaved==starNum then
			starLbl:setColor(G_ColorYellow)
		end
		chapterSp:addChild(starLbl,1)
		-- 星星图标
		local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
		starSp:setAnchorPoint(ccp(1,0.5))
		starSp:setScale(0.8)
		starSp:setPosition(starLbl:getPositionX()-75,2+starSp:getContentSize().height/2)
		chapterSp:addChild(starSp,1)
        
        local chapterStateName
        if flag == 0 then
        	chapterStateName = "story_chapter_pass.png"
        elseif flag==2 or flag==3 or flag==4 then
        	chapterStateName = "story_chapter_lock.png"
        end
        -- 关卡状态精灵
        if chapterStateName then
			local chapterStateSp = CCSprite:createWithSpriteFrameName(chapterStateName)
			chapterStateSp:setAnchorPoint(ccp(1,0.5))
			chapterStateSp:setPosition(ccp(chapterSp:getContentSize().width-10,chapterSp:getContentSize().height*0.6))
			chapterSp:addChild(chapterStateSp,1)
		end
        
        --未解锁条件不显示
	    -- if flag==2 or flag==3 or flag==4 then
	    --     local unlockStr
	    --     if flag==2 then
	    --         unlockStr=getlocal("equip_explore_unlock",{msgStr})
	    --     elseif flag==3 then
	    --         unlockStr=getlocal("equip_challange_noOpne",{msgStr})    
	    --     elseif flag==4 then
	    --         unlockStr=getlocal("alliance_notOpen")
	    --     end
	    --     local unlockLb = GetTTFLabelWrap(unlockStr,30,CCSize(G_VisibleSizeWidth-60, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    --     unlockLb:setAnchorPoint(ccp(0.5,1))
	    --     unlockLb:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height - 10))
	    --     bgSp:addChild(unlockLb,3)
	    --     unlockLb:setColor(G_ColorRed)
	    -- end
    
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

    elseif fn=="ccScrollEnable" then
      if newGuidMgr:isNewGuiding()==true then
           return 0
      else
           return 1
      end
	end
end

--删除当前已有的某章的关卡地图，替换成需要的章节的关卡地图
function heroEquipExploreTab:createExploreMap(sid)
	if self.heroEquipExploreDialog then
		self.heroEquipExploreDialog:removeFromParentAndCleanup(true)
		self.heroEquipExploreDialog = nil
	end
	require "luascript/script/game/scene/gamedialog/storyDialog/heroEquipExplorePointDialog"
    self.heroEquipExploreDialog=heroEquipExplorePointDialog:new(sid,self,nil)
    self.heroEquipExploreDialog:init(self.layerNum+1)
    return self.heroEquipExploreDialog
end

function heroEquipExploreTab:getStoryMap()
    return self.heroEquipExploreDialog
end

function heroEquipExploreTab:refresh()
    if self and self.bgLayer and self.tv then
	    self.tv:reloadData()
    end
	-- 刷新小关卡地图
	if self and self.heroEquipExploreDialog then
		self.heroEquipExploreDialog:refreshData()
	end
end

-- function heroEquipExploreTab:updateTech()
-- 	if self.parent then
-- 		self.parent:updateHeadTech()
-- 	end
-- end

function heroEquipExploreTab:textureDispose()	
	if self.picNameDispose and SizeOfTable(self.picNameDispose) then
		for k,v in pairs(self.picNameDispose) do
			CCTextureCache:sharedTextureCache():removeTextureForKey(v)
		end
	end
end
function heroEquipExploreTab:setDisplay(bool)
    if self.bgLayer then
        if bool==true then
            self.bgLayer:setVisible(true)
        else
            self.bgLayer:setVisible(false)
        end
        if self.heroEquipExploreDialog then
			self.heroEquipExploreDialog:setDisplay(bool)
		end
    end
    
end

-- 显示选择章节的页面,需要调用父layer显示
function heroEquipExploreTab:setShow()
	if self.parent~=nil then
		self.parent:setShow()
	end
end

-- 隐藏选择章节的页面,需要调用父layer隐藏
function heroEquipExploreTab:setHide()
	if self.parent~=nil then
		self.parent:setHide()
	end
end

-- 子layer释放之后 清楚数据
function heroEquipExploreTab:clearMapDialog()
	self.heroEquipExploreDialog = nil
end

function heroEquipExploreTab:dispose()
	if self.heroEquipExploreDialog then
		self.heroEquipExploreDialog:dispose()
	end

	self:textureDispose()
	self.picNameDispose=nil

	self.parent=nil
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self.tv=nil
	self.layerNum=nil
	self.heroEquipExploreDialog=nil

	self=nil
end
