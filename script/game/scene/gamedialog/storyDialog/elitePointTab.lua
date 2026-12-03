-- 精英关卡的Tab  （剧情战役）
elitePointTab={}

function elitePointTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.tv=nil
	self.layerNum=nil
	-- 小关卡地图layer
	self.eliteMapDialog=nil
	-- 存储图片名，用于释放资源
	self.picNameDispose={}
	self.maxChapterNum=0

	require "luascript/script/game/scene/gamedialog/storyDialog/eliteMapDialog"

	return nc
end



function elitePointTab:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self.maxChapterNum = elitePointVoApi:getMaxNum()
	self:initTableView()

	return self.bgLayer
end

--设置对话框里的tableView
function elitePointTab:initTableView()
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
function elitePointTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		-- 最大的关卡章节数
		local maxChapterNum = self.maxChapterNum
		-- 已经解锁的关卡章节数, 未全解锁的时候多显示两个未解锁的
		local unLockNum=tonumber(elitePointVoApi:getUnlockChapterNum()) + 1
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
		
  		-- 最大的关卡章节数
		local maxChapterNum = elitePointVoApi:getMaxNum()
		-- 当前章节索引
		local chapterUnLockNum=tonumber(elitePointVoApi:getUnlockChapterNum()) + 1
		-- 防止章节越界
		if chapterUnLockNum>maxChapterNum then
			chapterUnLockNum = maxChapterNum
		end
		local chapterIndex = chapterUnLockNum - idx
        -- 存储所有加载的图片名
        local buttonPicName = "boatImage/story/eliteChapter/elite_chapter_"..chapterIndex..".jpg"
        table.insert(self.picNameDispose,idx+1,buttonPicName)
        -- 关卡配置
		local storyCfg = elitePointVoApi:getCfgBySid(chapterIndex)
		-- 当前章节的数据对象
		local chapterVo = elitePointVoApi:getElitePointVoBySid(chapterIndex)
		local function cellClick(object,name,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            	PlayEffect(audioCfg.mouseClick)
	        	if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            if tag==nil or tag>elitePointVoApi:getUnlockChapterNum() then
	            	local function showUnlockCondition()
						local td=smallDialog:new()
						local flagTb = elitePointVoApi:getChapterUnlockFlag(tag)
						-- 解锁条件：
						local str0 = getlocal("elite_unlock_condition")
						-- 解锁需要玩家等级
						local needPlayerLv = flagTb[1]>0 and flagTb[1] or (0-flagTb[1])
						local str1 = getlocal("elite_chapter_un_lock_1",{needPlayerLv})
						-- 解锁需要改船厂等级
						local needBuildLv = flagTb[2]>0 and flagTb[2] or (0-flagTb[2])
						-- 改船厂名字
						local buildName = getlocal(buildingCfg[14].buildName)
						local str2 = getlocal("elite_chapter_un_lock_2",{buildName,needBuildLv})
						-- 解锁需要同级关卡获得满星
						local chapterCfg = checkPointVoApi:getCfgBySid(tag)
						local chapterName = chapterCfg~=nil and getlocal(chapterCfg.description) or " "
						local starNum = checkPointVoApi:getChapterNum()*checkPointVoApi:getChapterStarNum()
						local str3 = getlocal("elite_chapter_un_lock_3",{chapterName,starNum})
						-- 解锁需要通关前一章精英关卡
						local str4 = getlocal("elite_chapter_un_lock_4",{(tag-1)})
						local color1 = flagTb[1]>0 and G_ColorGreenLine or G_ColorRed
						local color2 = flagTb[2]>0 and G_ColorGreenLine or G_ColorRed
						local color3 = flagTb[3]>0 and G_ColorGreenLine or G_ColorRed
						local color4 = flagTb[4]>0 and G_ColorGreenLine or G_ColorRed
						local tabStr
						local tabColor
						if tag==1 then
							tabStr = {" ",str3," ",str2," ",str1," ",str0," "}
							tabColor = {nil,color3,nil,color2,nil,color1,nil,G_ColorWhite,nil}
						else
							tabStr = {" ",str4," ",str3," ",str2," ",str1," ",str0," "}
							tabColor = {nil,color4,nil,color3,nil,color2,nil,color1,nil,G_ColorWhite,nil}
						end
						local fontSize = G_textSize
						if G_getCurChoseLanguage()=="fr" then
							fontSize = 25
						end
						local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,tabColor)
						sceneGame:addChild(dialog,self.layerNum+1)
					end
					showUnlockCondition()
	            	do return end 
	            end
	            local chapterSp = tolua.cast(cell:getChildByTag(tag) ,"LuaCCScale9Sprite")
	        	if chapterSp==nil then
	        		return
	        	end
	        	local function handler()
	        		self.eliteMapDialog=eliteMapDialog:new(tag)
		       		local dialog=self.eliteMapDialog:init(self.layerNum+1,self)
		       		sceneGame:addChild(dialog,self.layerNum+1)
		       		-- 加入到刷新队列，逐帧刷新
		       		table.insert(base.allNeedRefreshDialogs,8088,self.eliteMapDialog)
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
		-- -- 关卡状态的图片名
		local chapterStateName = "story_chapter_lock.png"
		local chapterStateVisible = false
		-- print("chapterIndex",chapterIndex,elitePointVoApi:getUnlockChapterNum(),elitePointVoApi:getUnlockPointNum())
		--第一行显示下一个未解锁章节
		if chapterIndex>tonumber(elitePointVoApi:getUnlockChapterNum()) then
			isEnabled = false
			chapterStateName = "story_chapter_lock.png"
			chapterStateVisible = true
		elseif chapterIndex<tonumber(elitePointVoApi:getUnlockChapterNum()) then
			chapterStateName = "story_chapter_pass.png"
			chapterStateVisible = true
		elseif chapterIndex==tonumber(elitePointVoApi:getUnlockChapterNum()) then
			chapterStateName = "story_chapter_pass.png"
			local chapterNum = chapterIndex*tonumber(elitePointVoApi:getPointNum())
			if tonumber(elitePointVoApi:getMaxPassPointSid())==chapterNum then
				chapterStateVisible = true
			end
		-- elseif chapterIndex==tonumber(elitePointVoApi:getMaxNum()) then
		-- 	if tonumber(elitePointVoApi:getUnlockPointNum())>=(tonumber(elitePointVoApi:getMaxNum())*tonumber(elitePointVoApi:getPointNum())) then
		-- 		chapterStateName = "story_chapter_pass.png"
		-- 		chapterStateVisible = true
		-- 	end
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
		chapterStateSp:setAnchorPoint(ccp(1,0.5))
		chapterStateSp:setPosition(ccp(buttonItem:getContentSize().width-10,buttonItem:getContentSize().height*0.6))
		chapterStateSp:setVisible(chapterStateVisible)
		buttonItem:addChild(chapterStateSp,1)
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
		if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
			fontSize = 24
        elseif G_getCurChoseLanguage()=="ru" then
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
			starLbl:setColor(G_ColorYellow)
		end
		buttonItem:addChild(starLbl,1)
		-- 星星图标
		local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
		starSp:setAnchorPoint(ccp(1,0.5))
		starSp:setScale(0.8)
		starSp:setPosition(starLbl:getPositionX()-47,2+starSp:getContentSize().height/2-1)
		buttonItem:addChild(starSp,1)

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

    elseif fn=="ccScrollEnable" then
       return 1
	end
end

function elitePointTab:createStoryMap(sid)
	if self.eliteMapDialog then
		self.eliteMapDialog:removeFromParentAndCleanup(true)
		self.eliteMapDialog = nil
	end
	self.eliteMapDialog=eliteMapDialog:new(sid)
    return self.eliteMapDialog
end

function elitePointTab:getStoryMap()
    return self.eliteMapDialog
end

function elitePointTab:refresh()
	self.tv:reloadData()
	-- 刷新小关卡地图
	if self.eliteMapDialog then
		self.eliteMapDialog:refresh()
	end
end

function elitePointTab:updateTech()
	if self.parent then
		self.parent:updateHeadTech()
	end
end

function elitePointTab:textureDispose()	
	if self.picNameDispose and SizeOfTable(self.picNameDispose) then
		for k,v in pairs(self.picNameDispose) do
			CCTextureCache:sharedTextureCache():removeTextureForKey(v)
		end
	end
end
function elitePointTab:setDisplay(bool)
    if self.bgLayer then
        if bool==true then
            self.bgLayer:setVisible(true)
        else
            self.bgLayer:setVisible(false)
        end
        if self.eliteMapDialog then
			self.eliteMapDialog:setDisplay(bool)
		end
    end
    
end

-- 显示选择章节的页面,需要调用父layer显示
function elitePointTab:setShow()
	if self.parent~=nil then
		self.parent:setShow()
	end
end

-- 隐藏选择章节的页面,需要调用父layer隐藏
function elitePointTab:setHide()
	if self.parent~=nil then
		self.parent:setHide()
	end
end

-- 子layer释放之后 清楚数据
function elitePointTab:clearMapDialog()
	self.eliteMapDialog = nil
end

function elitePointTab:dispose()
	if self.eliteMapDialog then
		self.eliteMapDialog:dispose()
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
	self.eliteMapDialog=nil
	self.maxChapterNum=nil

	self=nil
end
