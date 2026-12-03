-- 关卡的Tab
checkPointTab={}

function checkPointTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil
	-- 小关卡地图layer
	self.storyMapDialog=nil
	-- 存储图片名，用于释放资源
	self.picNameDispose={}
	self.maxChapterNum=0

	self.newPass = nil--刚刚通关的章节
	self.newUnlock = nil--新解锁的章节

	require "luascript/script/game/scene/gamedialog/storyDialog/storyMapDialog"

	return nc
end



function checkPointTab:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	-- local function nilFunc()
	-- 	-- body
	-- end
	-- local inRect = CCRect(20,20,10,10)
	-- local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemRedBg.png",inRect,nilFunc)
	-- bgSp:setContentSize(size)
	-- bgSp:setAnchorPoint(ccp(0,0))
	-- bgSp:setPosition(ccp(0,0))
	-- self.bgLayer:addChild(bgSp)
	self.maxChapterNum = checkPointVoApi:getMaxNum()
	self:initTableView()

	return self.bgLayer
end

-- function checkPointTab:updateHeadTech()
--     local techFlag=checkPointVoApi:getTechFlag()
--     if techFlag==-1 then
--         local function challengeRewardlistCallback(fn,data)
--             local ret,sData=base:checkServerData(data)
--             if ret==true then
--                 -- self:showHeadTech()
--                 checkPointVoApi:setTechFlag(1)
--             end
--         end
--         socketHelper:challengeRewardlist(challengeRewardlistCallback)
--     else
--         -- self:showHeadTech()
--     end
-- end

--设置对话框里的tableView
function checkPointTab:initTableView()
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

	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
	if state == "end" and taskCfg.type == "jq3" then
		local unLockNum=tonumber(checkPointVoApi:getUnlockNum())
		self.tv:recoverToRecordPoint(ccp(0,G_SH-290-184*unLockNum))
	end

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function checkPointTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		-- 最大的关卡章节数
		local maxChapterNum = self.maxChapterNum
		-- 已经解锁的关卡章节数, 未全解锁的时候多显示两个未解锁的
		local unLockNum=tonumber(checkPointVoApi:getUnlockNum()) + 2
		if unLockNum>maxChapterNum then
			unLockNum = maxChapterNum
		end
		-- +1 显示下一个待解锁的章节
		return unLockNum
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,184)
		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		-- local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop.png",CCRect(20,20,10,10),nilFunc)
  --       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, 175))
  --       backSprie:ignoreAnchorPointForPosition(false)
  --       backSprie:setAnchorPoint(ccp(0.5,0.5))
  --       backSprie:setIsSallow(false)
  --       backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,70))
  --       cell:addChild(backSprie,1)
  		-- 最大的关卡章节数
		local maxChapterNum = checkPointVoApi:getMaxNum()
		-- 当前章节索引
		local chapterUnLockNum=tonumber(checkPointVoApi:getUnlockNum()) + 2
		-- 防止章节越界
		if chapterUnLockNum>maxChapterNum then
			chapterUnLockNum = maxChapterNum
		end
		local chapterIndex = chapterUnLockNum - idx
        -- 存储所有加载的图片名
        local buttonPicName = "boatImage/story/chapter/story_chapter_"..chapterIndex..".jpg"
		if chapterIndex == 30 or chapterIndex == 31 then
			buttonPicName = "boatImage/story/chapter/story_chapter_"..chapterIndex..".png"
		end
        table.insert(self.picNameDispose,idx+1,buttonPicName)
        -- 关卡配置
		local storyCfg = checkPointVoApi:getCfgBySid(chapterIndex)
		-- 当前章节的数据对象
		local chapterVo = checkPointVoApi:getCheckPointVoBySid(chapterIndex)
		local function cellClick(object,name,tag)
        	-- if self.tv:getIsScrolled()==true then
         --        do return end
         --    end
         --    if self.isMoved==true then
         --    	do return end
         --    end
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            	PlayEffect(audioCfg.mouseClick)
	        	if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            if tag==nil or tag>checkPointVoApi:getUnlockNum() then
	            	return 
	            end
	            local chapterSp = tolua.cast(cell:getChildByTag(tag) ,"LuaCCScale9Sprite")
	        	if chapterSp==nil then
	        		return
	        	end
	        	local function handler()
                    newGuidMgr:toNextAfterDone()
	        		self.storyMapDialog=storyMapDialog:new(tag)
		       		local dialog=self.storyMapDialog:init(self.layerNum+1,self)
		       		sceneGame:addChild(dialog,self.layerNum+1)
		       		-- 加入到刷新队列，逐帧刷新
		       		table.insert(base.allNeedRefreshDialogs,8088,self.storyMapDialog)
	        	end
	        	local scaleToBig = CCScaleTo:create(0.1,0.95,0.95)
		        local scaleToNomal = CCScaleTo:create(0.1,1,1)
		        local callbackFunc = CCCallFuncN:create(handler)
		        local acArr=CCArray:create()
		        acArr:addObject(scaleToBig)
		        acArr:addObject(scaleToNomal)
		        acArr:addObject(callbackFunc)
		        local seq = CCSequence:create(acArr)
		        chapterSp:runAction(seq)
		    end
        end
		-- 章节按钮背景
        local backBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop.png",CCRect(20,20,10,10),cellClick)
	    backBgSp:setOpacity(0)
	    backBgSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,172))
	    backBgSp:setAnchorPoint(ccp(0.5,0.5))
	    backBgSp:setTag(chapterIndex)
	    backBgSp:setPosition(self.bgLayer:getContentSize().width/2,92)
	    backBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(backBgSp)
        local isEnabled = true
		-- 关卡状态的图片名
		local chapterStateName = "story_chapter_lock.png"
		local chapterStateVisible = false
		--第一行显示下一个未解锁章节
		if chapterIndex>tonumber(checkPointVoApi:getUnlockNum()) then
			isEnabled = false
			chapterStateName = "story_chapter_lock.png"
			chapterStateVisible = true
		elseif chapterIndex<tonumber(checkPointVoApi:getUnlockNum()) then
			chapterStateName = "story_chapter_pass.png"
			chapterStateVisible = true
		elseif chapterIndex==tonumber(checkPointVoApi:getMaxNum()) then
			if tonumber(checkPointVoApi:getUnlockChapterNum())>(tonumber(checkPointVoApi:getMaxNum())*tonumber(checkPointVoApi:getChapterNum())) then
				chapterStateName = "story_chapter_pass.png"
				chapterStateVisible = true
			end
		end
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		-- 章节按钮
        local buttonItem
        if isEnabled==true then
        	buttonItem = CCSprite:create(buttonPicName)
        else
        	buttonItem = GraySprite:create(buttonPicName)
        end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		buttonItem:setAnchorPoint(ccp(0.5,0.5))
	    buttonItem:setPosition(backBgSp:getContentSize().width/2,92)
		backBgSp:addChild(buttonItem,1)
		

		-- 关卡状态精灵
		local chapterStateSp = CCSprite:createWithSpriteFrameName(chapterStateName)
		chapterStateSp:setAnchorPoint(ccp(0.5,0.5))
		chapterStateSp:setPosition(ccp(buttonItem:getContentSize().width-73,buttonItem:getContentSize().height*0.6))
		chapterStateSp:setVisible(chapterStateVisible)
		buttonItem:addChild(chapterStateSp,1)
		if isEnabled == true and chapterStateVisible == false then
			self.newUnlock = {buttonItem,buttonPicName}--chapterStateSp
		elseif chapterStateName == "story_chapter_pass.png" and self.newPass == nil then
			self.newPass = chapterStateSp
		end
		-- 空方法
		local function nilFunc()
        end
		-- 章节名称的黑色背景条
		local blackBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("story_black.png",CCRect(1,1,1,1),nilFunc)
		blackBgSp:setContentSize(CCSizeMake(buttonItem:getContentSize().width,40))
		blackBgSp:setAnchorPoint(ccp(0,0))
		blackBgSp:setPosition(ccp(0,0))
		buttonItem:addChild(blackBgSp,1)
		local fontSize = 28
		if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
			fontSize = 22
		end
		-- 章节名称
		local chapterName = storyCfg.description
		local chapterLbl = GetTTFLabel(getlocal(chapterName),G_t4)
		chapterLbl:setAnchorPoint(ccp(0,0))
		chapterLbl:setPosition(10,2+5)
		buttonItem:addChild(chapterLbl,1)
		-- chapterLbl:setColor(G_subTitleColor)
		-- 已有星星的label
		local starHaved = chapterVo.starNum or 0
		local starNum = storyCfg.count * 3
		local starLbl = GetTTFLabel(starHaved.."/"..starNum,G_subTitleSize)
		starLbl:setAnchorPoint(ccp(1,0))
		starLbl:setPosition(buttonItem:getContentSize().width-20,2+5)
		if starHaved==starNum then
			-- starLbl:setColor(G_ColorYellow)
		end
		buttonItem:addChild(starLbl,1)
		-- 星星图标
		local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
		starSp:setAnchorPoint(ccp(1,0.5))
		starSp:setScale(0.8)
		starSp:setPosition(starLbl:getPositionX()-75,2+starSp:getContentSize().height/2)
		buttonItem:addChild(starSp,1)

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

function checkPointTab:createStoryMap(sid)
	if self.storyMapDialog then
		self.storyMapDialog:removeFromParentAndCleanup(true)
		self.storyMapDialog = nil
	end
	self.storyMapDialog=storyMapDialog:new(sid)
    return self.storyMapDialog
end

function checkPointTab:getStoryMap()
    return self.storyMapDialog
end

function checkPointTab:refresh()
	self.newPass = nil
	self.newUnlock = nil

	self.tv:reloadData()

	local state,taskCfg,step = chapterTaskVoApi:getGuideState()
	if state == "end" and taskCfg.type == "jq3" then
		local unLockNum=tonumber(checkPointVoApi:getUnlockNum())
		self.tv:recoverToRecordPoint(ccp(0,G_SH-290-184*unLockNum))
	end
	
	-- 刷新小关卡地图
	if self.storyMapDialog then
		self.storyMapDialog:refresh()
	end
end

function checkPointTab:updateTech()
	if self.parent then
		self.parent:updateHeadTech()
	end
end

function checkPointTab:textureDispose()	
	if self.picNameDispose and SizeOfTable(self.picNameDispose) then
		for k,v in pairs(self.picNameDispose) do
			CCTextureCache:sharedTextureCache():removeTextureForKey(v)
		end
	end
end
function checkPointTab:setDisplay(bool)
    if self.bgLayer then
        if bool==true then
            self.bgLayer:setVisible(true)
        else
            self.bgLayer:setVisible(false)
        end
        if self.storyMapDialog then
			self.storyMapDialog:setDisplay(bool)
		end
    end
    
end

-- 显示选择章节的页面,需要调用父layer显示
function checkPointTab:setShow()
	if base.storyOptimizeSwitch == 1 and checkPointVoApi:getIsPassedChapter() == true then
		local delayTime = CCDelayTime:create(0.1)
		local function playFun()
			self:playUnlockAction()
		end
	    local callFunc=CCCallFunc:create(playFun)
	    local seq=CCSequence:createWithTwoActions(delayTime,callFunc)
	    self.bgLayer:runAction(seq)
	end
	if self.parent~=nil then
		self.parent:setShow()
	end
end

-- 隐藏选择章节的页面,需要调用父layer隐藏
function checkPointTab:setHide()
	if self.parent~=nil then
		self.parent:setHide()
	end
end

-- 子layer释放之后 清楚数据
function checkPointTab:clearMapDialog()
	self.storyMapDialog = nil
end

--播放章节解锁动画
function checkPointTab:playUnlockAction()
	if self.newPass and checkPointVoApi:getIsPassedChapter() == true then
		checkPointVoApi:setIsPassedChapter(false)
		self.newPass:setVisible(true)
		self.newPass:setScale(4)
        self.newPass:setOpacity(0)

        local buttonItem,buttonPicName,buttonItemGray
        if self.newUnlock then
			buttonItem = tolua.cast(self.newUnlock[1],"CCSprite")
			local grayItem = tolua.cast(buttonItem:getChildByTag(11),"CCSprite")
        	if grayItem then
        		grayItem:removeFromParentAndCleanup(true)
	        	grayItem = nil
            end
            buttonPicName = self.newUnlock[2]

            buttonItem:setOpacity(0)

			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			-- 章节按钮
	        buttonItemGray = GraySprite:create(buttonPicName)
	        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			buttonItemGray:setAnchorPoint(ccp(0.5,0.5))
		    buttonItemGray:setPosition(getCenterPoint(buttonItem))
			buttonItem:addChild(buttonItemGray,1)
			buttonItemGray:setTag(11)
		end

		local fadeIn=CCFadeIn:create(0.4)
		local ccScaleTo = CCScaleTo:create(1,1)
		local acArr = CCArray:create()
	    acArr:addObject(fadeIn)
	    acArr:addObject(ccScaleTo)

	    local function playNext2()
	    	if buttonItem then
	    		local grayItem = tolua.cast(buttonItem:getChildByTag(11),"CCSprite")
	        	if grayItem then
	        		grayItem:removeFromParentAndCleanup(true)
		        	grayItem = nil
	            end

	        	local fadeIn = CCFadeIn:create(0.4)
	            local fadeOut = CCFadeOut:create(0.4)
	            local fadeSeq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
	            local repeatByTimes = CCRepeat:create(fadeSeq,2)
				buttonItem:runAction(CCSequence:createWithTwoActions(repeatByTimes,fadeIn))
			end
	    end

		local function playUnlock()
			if buttonItem then
		        local pzFrameName="story_chapter_lock.png"
				local unlockSp=CCSprite:createWithSpriteFrameName(pzFrameName)
				unlockSp:setPosition(ccp(buttonItem:getContentSize().width-73,buttonItem:getContentSize().height*0.6))
				buttonItem:addChild(unlockSp,2)
                
                local function removeUnlockSp()
					unlockSp:stopAllActions()
					unlockSp:removeFromParentAndCleanup(true)
					unlockSp = nil
					playNext2()
				end
				local removeFun = CCCallFuncN:create(removeUnlockSp)

				if G_getCurChoseLanguage() =="cn" then
					local pzArr=CCArray:create()
					for kk=1,4 do
					    local nameStr="story_unlockAc"..kk..".png"
					    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
					    pzArr:addObject(frame)
					end
					local animation=CCAnimation:createWithSpriteFrames(pzArr)
					animation:setDelayPerUnit(0.1)
					local animate=CCAnimate:create(animation)
					
					local seq = CCSequence:createWithTwoActions(animate,removeFun)
					unlockSp:runAction(seq)
				else
					local fadeIn = CCFadeIn:create(0.4)
		            local fadeOut = CCFadeOut:create(0.4)
		            local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)
		            local repeatByTimes = CCRepeat:create(fadeSeq,2)
		            local acArr = CCArray:create()
		            acArr:addObject(repeatByTimes)
		            acArr:addObject(fadeOut)
		            acArr:addObject(removeFun)
		            local seq = CCSequence:create(acArr)
					unlockSp:runAction(seq)
				end
			end
		end

		local function playNext()
			self.newPass:stopAllActions()
			playUnlock()
	    end
	    local playFun = CCCallFuncN:create(playNext)
	    acArr:addObject(playFun)
	    local seq=CCSequence:create(acArr)
		self.newPass:runAction(seq)
	end	
end

function checkPointTab:dispose()
	if self.storyMapDialog then
		self.storyMapDialog:dispose()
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
	self.storyMapDialog=nil
	self.maxChapterNum=nil
	self.newPass = nil
	self.newUnlock = nil

	self=nil
end
