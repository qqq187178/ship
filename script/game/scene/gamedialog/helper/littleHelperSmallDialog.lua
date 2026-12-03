littleHelperSmallDialog=smallDialog:new()

function littleHelperSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogHeight=400
	self.dialogWidth=550

	self.conditionTb={
	--小助手
	{id=1,title=getlocal("littleHelper_title"),btn={{name=getlocal("littleHelper_todevelop")},{name=getlocal("littleHelper_tostrong")},{name=getlocal("littleHelper_bored")},{name=getlocal("littleHelper_bright")}}},
	--我想发展
	{id=2,title=getlocal("littleHelper_todevelop"),btn={{name=getlocal("sample_build_name_07"),event="zhihuizhongxin",stepid=1,homeBuild=1},{name=getlocal("shipBuilding"),event="shipBuilding",stepid=3,homeBuild=11},{name=getlocal("littleHelper_moreResource"),event="moreResource",stepid=5},{name=getlocal("sample_build_name_08"),event="keyanzhongxin",stepid=7,homeBuild=3},{name=getlocal("littleHelper_activityGift"),event="activityGift",stepid=9},{name=getlocal("littleHelper_loginGift"),event="loginGift",stepid=11}}},
	--我要变强
	{id=3,title=getlocal("littleHelper_tostrong"),btn={{name=getlocal("littleHelper_seniorShip"),event="produceShip",stepid=13,homeBuild=11},{name=getlocal("littleHelper_addTroops"),event="addTroops",stepid=16},{name=getlocal("littleHelper_NBSkill"),event="NBSkill",stepid=18},{name=getlocal("littleHelper_seniorTech"),event="seniorTech",stepid=21,homeBuild=3}}},
	--我很无聊
	{id=4,title=getlocal("littleHelper_bored"),btn={{name=getlocal("littleHelper_motive"),event="motive",stepid=24},{name=getlocal("littleHelper_toChat"),event="toChat",stepid=26},{name=getlocal("littleHelper_addFriends"),event="addFriends",stepid=28},{name=getlocal("littleHelper_toLookRank"),event="toLookRank",stepid=30}}},
	--我想爽爽
	{id=5,title=getlocal("littleHelper_bright"),btn={{name=getlocal("littleHelper_toStory"),event="toStory",stepid=31},{name=getlocal("littleHelper_toRaven"),event="toRaven",stepid=33},{name=getlocal("littleHelper_toCollect"),event="toCollect",stepid=35},{name=getlocal("littleHelper_toDailyTask"),event="toDailyTask",stepid=37},{name=getlocal("littleHelper_toAlliance"),event="toAlliance",stepid=40,homeBuild=7},{name=getlocal("littleHelper_toSpeedup"),event="toSpeedup",stepid=42}}},
}
	return nc
end

function littleHelperSmallDialog:create(id,layerNum)
    local sd=littleHelperSmallDialog:new()
    sd:init(id,layerNum)
    return sd

end
function littleHelperSmallDialog:init(id,layerNum)
    self.isTouch=false
    self.isUseAmi=false
    local conditionCfg = self.conditionTb[id]
    local function touchHandler()
    	PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    
    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)


    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchHandler);
    dialogBg:setContentSize(CCSizeMake(600,450))
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(500,300)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchHandler);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);

    local titleSp = CCSprite:createWithSpriteFrameName("guideHelperTitle.png")
    titleSp:setAnchorPoint(ccp(0.5,0))
    titleSp:setPosition(self.bgSize.width/2+50,self.bgSize.height-20)
    dialogBg:addChild(titleSp)
    
     local titleLb=GetTTFLabel(conditionCfg.title,G_t11)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(titleSp:getContentSize().width/2,titleSp:getContentSize().height/2))
    titleSp:addChild(titleLb)

    local descPosX = 220
    if G_getCurChoseLanguage()=="ar" then
    	descPosX = 190
    end
    local descLb = GetTTFLabelWrap(getlocal("littleHelper_desc"),G_t4,CCSizeMake(self.bgSize.width-220,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(descPosX,self.bgSize.height-50)
    dialogBg:addChild(descLb)
    -- descLb:setColor(G_ColorYellow)

    local function clickGirl()
    	PlayEffect(audioCfg.mouseClick)
    	
    	local function funcEnd( ... )
    		if self.girlSp ~=nil then
    			self.girlSp:stopAllActions()
		    end
		    self:close()
		    if id ~= 1 then
	       		littleHelperSmallDialog:create(1,3)
	       	end
    	end
    	local func = CCCallFunc:create(funcEnd)
	    local fadeOut=CCTintTo:create(0.1,200,200,200)
	    local fadeIn=CCTintTo:create(0.1,255,255,255)
	    local arr = CCArray:create()
	    arr:addObject(fadeOut)
	    arr:addObject(fadeIn)
	    arr:addObject(func)
	    local seq=CCSequence:create(arr)
	    self.girlSp:runAction(seq)
    	

    end
    if self.girlSp ~=nil then
    	self.girlSp:removeFromParentAndCleanup(true)
    	self.girlSp=nil
    end
    self.girlSp = LuaCCSprite:createWithSpriteFrameName("guideHelperGirl.png",clickGirl)
    self.girlSp:setAnchorPoint(ccp(0,0))
    self.girlSp:setTouchPriority(-(layerNum-1)*20-2)
    self.girlSp:setPosition(-60,40)
    dialogBg:addChild(self.girlSp)



    local function nilFun()
	end
    local capInSet = CCRect(20, 20, 10, 10);
	self.panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("guideHelperSp.png",capInSet,nilFun)
	self.panelLineBg:setAnchorPoint(ccp(0,0))
	self.panelLineBg:setPosition(ccp(20,20))
	self.panelLineBg:setContentSize(CCSizeMake(self.bgSize.width-40,self.bgSize.height-100))
	dialogBg:addChild(self.panelLineBg)

	if conditionCfg.btn then
		if id ~=1 then
			local skinVersion = G_getSkinVersion()
			if G_isIphone5()==true or G_isIphoneX() == true then
				if base.newMainUi==1 then
					require "luascript/script/config/gameconfig/littleHelperCfg2016_i5"
				else
					if skinVersion==0 then
						require "luascript/script/config/gameconfig/littleHelperCfg_i5"
					elseif skinVersion == 1 then
						require "luascript/script/config/gameconfig/littleHelperCfgNew_i5"
					end
				end
			else
				if base.newMainUi==1 then
					require "luascript/script/config/gameconfig/littleHelperCfg2016"
				else
					if skinVersion==0 then
						require "luascript/script/config/gameconfig/littleHelperCfg"
					elseif skinVersion == 1 then
						require "luascript/script/config/gameconfig/littleHelperCfgNew"
					end
				end
			end
            require "luascript/script/game/scene/gamedialog/helper/littleHelperGuide"
        elseif id == 1 and base.publicNumber == 1 then
	       table.insert(conditionCfg.btn,{name=getlocal("publicNumber_helpName")})
		end
		for k,v in pairs(conditionCfg.btn) do
			if v  then
				local function onClick()
					if littleHelperGuide and littleHelperGuide.isGuiding==true then
						do return end
					end
			        PlayEffect(audioCfg.mouseClick)
			        self:close()	        
			        if id == 1 then
			        	if k == 5 then
                            smallDialog:showCodeRewardDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,3)
			        	else
				        	littleHelperSmallDialog:create(k+1,3)
				        end
			        elseif id == 2 then
			        	if v.event == "zhihuizhongxin" then
			        		
			        	elseif v.event == "shipBuilding" then
			        		
			        	elseif v.event == "moreResource" then

			        	elseif v.event == "keyanzhongxin" then
			        		
			        	elseif v.event == "activityGift" then
			        	elseif v.event == "loginGift" then
			        	end
			        elseif id == 3 then
			        	

			        elseif id == 4 then

			        	if v.event == "addFriends" then
    						if G_checkClickEnable()==false then
					            do
					                return
					            end
					        end
					        if newGuidMgr:isNewGuiding()==true then
								do return end
							end
							chatVoApi:showChatDialog(self.layerNum+1,0)
					    elseif v.event=="toLookRank" then
					       rankVoApi:clear()
					       require "luascript/script/game/scene/gamedialog/rankDialog"
					       local td=rankDialog:new()
					       local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("RankScene_honor")}
					       local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,3)
					       sceneGame:addChild(dialog,3)
			        	end

			        elseif id == 5 then
			        	if v.event == "toStory" then
			        		mainUI:reloadTv()
			        	elseif v.event =="toDailyTask" then
			        		mainUI:reloadTv()
			        	end
			        end
			        local homeBuild
			        if v.homeBuild~=nil then
			        	homeBuild=v.homeBuild
			        end

			        if v.stepid then
			        	littleHelperGuide:toNextStep(tonumber(v.stepid),homeBuild)
			        end
			        

			    end
			    local item=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClick,2,v.name,G_t8)
			    local menu=CCMenu:createWithItem(item);
			    item:setScale(0.8)
			    local posX = 150*((k-1)%3)+80
			    local posY = self.panelLineBg:getContentSize().height-80*(math.floor((k-1)/3))-60
			    menu:setPosition(ccp(posX,posY))
			    menu:setTouchPriority(-(layerNum-1)*20-3);
			    self.panelLineBg:addChild(menu)
			end
		end
	end	

end



