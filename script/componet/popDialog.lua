popDialog={}
function popDialog:new()
    local nc={
            container,
     touchDialogBg,
            isUseAmi,
            require4={}, --4个需求
            updateOnline=nil,
            isShow = false, -- 在线礼包奖励面板是否打开
            id,

          }
    setmetatable(nc,self)
    self.__index=self
    base.allShowedSmallDialog=base.allShowedSmallDialog+1
    return nc
end

--有评价奖励的评价面板, 有两个按钮, 与后台有交互
function popDialog:createEvaluate(container,layerNum,title,desc,award)
    local td=self:new()
    td:initEvaluate(container,layerNum,title,desc,award)
    self.isUseAmi=true
end

function popDialog:createNewGuid(container,layerNum,title,desc,award)
    local td=self:new()
    if base.storyOptimizeSwitch == 1 then
    	td:initNewGuid2(container,layerNum,title,desc,award)
    else
	    td:initNewGuid(container,layerNum,title,desc,award)
	end
    self.isUseAmi=true
end
function popDialog:createPowerSurge(container,layerNum,title,desc,award)
    local td=self:new()
    if base.storyOptimizeSwitch == 1 then
    	td:initPowerSurge2(container,layerNum,title,desc,award)
    else
	    td:initPowerSurge(container,layerNum,title,desc,award)
	end
    self.isUseAmi=true
end

-- --简单的评价面板, 只有三个按钮和一句话, 没有奖励
-- function popDialog:createSimpleEvaluate(container,layerNum)
--     local td=self:new()
--     td:initSimpleEvaluate(container,layerNum,title,desc)
--     self.isUseAmi=true
-- end

function popDialog:createNote(container,layerNum,title,desc,settingsKey,settingsValue)
    local td=self:new()
    td:initNote(container,layerNum,title,desc,settingsKey,settingsValue)
    self.isUseAmi=true
end

function popDialog:createVersionMigrate(container,layerNum,isNewVersion,isEnforce)
    local td=self:new()
    td:initVersionMigrate(container,layerNum,isNewVersion,isEnforce)
    self.isUseAmi=true
end

--实名认证领奖面板
function popDialog:createRealName(container,layerNum,recodeCallBack)
	if base.rnRegisterSwitch == 1 and base.getRNRegisterReward2 == 0 then
		local lvLimit = 0
        if playerCfg.rnRegister and playerCfg.rnRegister.level then
            lvLimit = tonumber(playerCfg.rnRegister.level)
        end
        if playerVoApi:getPlayerLevel() >= lvLimit then
            if (G_curPlatName()=="9002002" and G_Version>=31) or (G_curPlatName()=="9001001" and G_Version>=24) or G_curPlatName()=="0" then
                    local td=self:new()
                if G_getUserAge()~="" and tonumber(G_getUserAge()) and tonumber(G_getUserAge())>0 then
                    td:initRealName(container,layerNum,true,true)
                else
                    td:initRealName(container,layerNum,false,true)
                end
                --面板弹出之后回调更新记录
                if recodeCallBack then
                    recodeCallBack()
                end
                self.isUseAmi=true
            end
          --[[  else
                --  格式 3KW_22191996
                if base.platformUserId==nil then
                    do return end
                end
                local id=base.platformUserId
                if tonumber(base.platformUserId) == nil then
                    id = Split(base.platformUserId,"_")[2]
                end

                if G_curPlatName() =="9001001" or G_curPlatName() =="9003001" or G_curPlatName() =="0" then
                    local thetmpTb={}
                    thetmpTb["action"]="getChannel"
                    local thecjson=G_Json.encode(thetmpTb)
                    local thechannelid = G_accessCPlusFunction(thecjson)
                    if thechannelid and thechannelid~="" then
                        local mainChannelID=Split(thechannelid,"_")[1]
                        if mainChannelID then
                            local len=string.len(id)-string.len(mainChannelID)
                            if string.len(id)>len then
                                local temStr=string.sub(id, len+1, -1)
                                if temStr and temStr==mainChannelID then
                                    id=string.sub(id, 1, len)
                                end
                            end
                        end
                    end
                end

                local reqStr="user_id="..id

                local httpUrl="http://sdkapi.3k.com/?ct=uapi&ac=get_realname&"..reqStr
                local retStr=HttpRequestHelper:sendHttpRequestPost(G_getIsMustHttps(httpUrl),"") --G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),reqStr)
                if(retStr~="")then
                    local retData=G_Json.decode(retStr)
                    if retData and retData.data then
                        local td=self:new()
                        local idData = retData.data
                        if  idData.status and idData.status == true and idData.idcard then
                            td:initRealName(container,layerNum,true)
                        else
                            td:initRealName(container,layerNum,false)
                        end
                        --面板弹出之后回调更新记录
                        if recodeCallBack then
                            recodeCallBack()
                        end
                        self.isUseAmi=true
                    end
                end
            end--]]
		end
	end
end

-- 评价礼包
function popDialog:initEvaluate(parent,layerNum,title,desc,award)
    local function touchDialog()
          
    end

    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)


    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    dialogBg:setContentSize(CCSizeMake(600,500))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local function rightHandler()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.userevaluate~=nil and sData.data.userevaluate.reward~=nil then
                    local award=FormatItem(sData.data.userevaluate.reward) or {}
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(award, true)
                end
            else
            	--[[修改]]
            	playerVo:updateOnlineTime(playerVo.olt)
            end
            self:close()
        end

        socketHelper:userEvaluate(callback)
        self:goEvaluate()
    end
    
    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,getlocal("randomMoveIslandOK"),25)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(rightMenu)
    
     local function cancleHandler()

        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
              if sData.data.userevaluate~=nil and sData.data.userevaluate.reward~=nil then
                  local award=FormatItem(sData.data.userevaluate.reward) or {}
                  for k,v in pairs(award) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                  end
                  G_showRewardTip(award, true)
              end
            end
            self:close()
        end

        socketHelper:userEvaluate(callback)
        
     end
    
    

    --如果是阿拉伯，增加个下次提示按钮
    if((G_curPlatName()=="9013001" or G_curPlatName()=="9013002") and (playerVoApi:getPlayerLevel()%platCfg.platEvaluate[G_curPlatName()]==0) and  playerVoApi:getPlayerLevel()~=playerVoApi:getMaxLvByKey("roleMaxLevel")) then
    	local function nextShareHandler()
	    	self:close()
	    end
    	local nextItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",nextShareHandler,2,getlocal("share_next_tip"),25)
	    local nextMenu=CCMenu:createWithItem(nextItem);
	    nextMenu:setTouchPriority(-(layerNum-1)*20-3);
	    dialogBg:addChild(nextMenu)

	    local  cItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",cancleHandler,2,getlocal("share_no_tip"),25)
	    local cMenu=CCMenu:createWithItem(cItem);
	    cMenu:setTouchPriority(-(layerNum-1)*20-3);
	    dialogBg:addChild(cMenu)

    	rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2-nextItem:getContentSize().width-10,10))
    	cMenu:setPosition(ccp(dialogBg:getContentSize().width/2 + nextItem:getContentSize().width+10,10))
	    nextMenu:setPosition(ccp(dialogBg:getContentSize().width/2,10))
    else
    	local  cItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",cancleHandler,2,getlocal("cancel"),25)
	    local cMenu=CCMenu:createWithItem(cItem);
	    cMenu:setTouchPriority(-(layerNum-1)*20-3);
	    dialogBg:addChild(cMenu)

    	rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2-100,10))
    	cMenu:setPosition(ccp(dialogBg:getContentSize().width/2+100,10))
    end

  	local spriteIcon
  	if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
  		spriteIcon = CCSprite:create("public/woman.png");
		local spScaleX=0.45
	    spriteIcon:setScaleX(spScaleX)
	    spriteIcon:setScaleY(0.6)
		-- spriteIcon:setFlipX(true)
	    spriteIcon:setPosition(spriteIcon:getContentSize().width/2*spScaleX+11,dialogBg:getContentSize().height/2)
	else
		spriteIcon = CCSprite:createWithSpriteFrameName("GuideCharacter.png");
		spriteIcon:setAnchorPoint(ccp(0,0));
		spriteIcon:setPosition(-47,50)
	end
	self.container:addChild(spriteIcon,8)

	local spriteTitle = CCSprite:createWithSpriteFrameName("ShapeTank.png");
	spriteTitle:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle,2)

	local spriteTitle1 = CCSprite:createWithSpriteFrameName("ShapeGift.png");
	spriteTitle1:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle1:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle1,2)

	-- local spriteShapeAperture = CCSprite:createWithSpriteFrameName("ShapeAperture.png");
	-- spriteShapeAperture:setAnchorPoint(ccp(0.5,0.5));
	-- spriteShapeAperture:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	-- self.container:addChild(spriteShapeAperture,1)

	-- local spriteShapeEagle = CCSprite:createWithSpriteFrameName("ShapeEagle.png");
	-- spriteShapeEagle:setAnchorPoint(ccp(0.5,0.5));
	-- spriteShapeEagle:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-spriteShapeEagle:getContentSize().height/2-60)
	-- self.container:addChild(spriteShapeEagle,2)


    local function shapeDiaTouch()
    
    end
    local capInSet = CCRect(130, 70, 1, 1)
    local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("ShapeDialog.png",capInSet,shapeDiaTouch);
	--local spriteShapeDialog = CCSprite:createWithSpriteFrameName("ShapeDialog.png");
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0.5));
    spriteShapeDialog:setContentSize(CCSizeMake(430,160));
	spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-90)
	self.container:addChild(spriteShapeDialog,2)

	--[[local spriteShapeDialog = CCSprite:createWithSpriteFrameName("ShapeDialog.png");
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0.5));
	spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-spriteShapeDialog:getContentSize().height/2-90)
	self.container:addChild(spriteShapeDialog,2)]]

	local spriteShapeInfor = CCSprite:createWithSpriteFrameName("ShapeInfor.png");
	spriteShapeInfor:setAnchorPoint(ccp(0.5,0));
	spriteShapeInfor:setPosition(dialogBg:getContentSize().width/2+60,30)
	self.container:addChild(spriteShapeInfor,2)

	local titleLb=GetTTFLabel(getlocal("award"),30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(spriteShapeInfor:getContentSize().width/2,spriteShapeInfor:getContentSize().height+17))
	spriteShapeInfor:addChild(titleLb,2)
	titleLb:setColor(G_ColorYellowPro)
  
	-- local titleDesLb=GetTTFLabel(getlocal("getLotItems"),26)
	local titleDesLb=GetTTFLabelWrap(getlocal("evaluateGiftDesc"),22,CCSizeMake(340, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	if desc then
		titleDesLb=GetTTFLabelWrap(desc,22,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	else
		--titleDesLb:setColor(G_ColorYellowPro)
	end
	titleDesLb:setAnchorPoint(ccp(0.5,0.5))
	titleDesLb:setPosition(ccp(spriteShapeDialog:getContentSize().width/2+titleDesLb:getContentSize().width/2-275/2,spriteShapeDialog:getContentSize().height/2))
	spriteShapeDialog:addChild(titleDesLb,2)
  
	--if award then
	if title then
		local tLable=GetTTFLabel(title,30)
		tLable:setAnchorPoint(ccp(0.5,0.5))
		tLable:setPosition(ccp(dialogBg:getContentSize().width/2-60,dialogBg:getContentSize().height-108))
		spriteShapeInfor:addChild(tLable,2)
		tLable:setColor(G_ColorYellowPro)
	end
	if titleLb then
		titleLb:setPosition(ccp(dialogBg:getContentSize().width/2-60,spriteShapeInfor:getContentSize().height+17))	
	end
	if spriteShapeAperture then
		spriteShapeAperture:setPosition(dialogBg:getContentSize().width/2-40,dialogBg:getContentSize().height)
	end
	if spriteShapeEagle then
		spriteShapeEagle:setPosition(dialogBg:getContentSize().width/2+20,dialogBg:getContentSize().height-spriteShapeEagle:getContentSize().height/2-60)
	end
	if spriteShapeDialog then
		spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+20,dialogBg:getContentSize().height-spriteShapeDialog:getContentSize().height/2-93)
	end
	if spriteShapeInfor then
		spriteShapeInfor:setPosition(dialogBg:getContentSize().width/2+30,30)
	end
	if award then
		local awardNum=SizeOfTable(award)
		local function showInfoHandler(hd,fn,idx)
			local item=award[idx]
			if item and item.name and item.pic and item.num and item.desc then
				require "luascript/script/componet/propInfoDialog"
                propInfoDialog:create(sceneGame,item,layerNum+1)
			end
		end
		for k,v in pairs(award) do
			if v and v.pic and v.num then
				local icon
				local pic=v.pic
				--local startIndex,endIndex=string.find(pic,"^rank(%d+).png$")
				local iconScaleX=1
				local iconScaleY=1
				--[[
				if startIndex~=nil and endIndex~=nil then
					icon=GetBgIcon(pic)
				else
				icon = CCSprite:createWithSpriteFrameName(pic)
				]]
				icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
				if icon:getContentSize().width>100 then
					iconScaleX=iconScaleX*100/150
					iconScaleY=iconScaleX*100/150
				end
				icon:setScaleX(iconScaleX)
				icon:setScaleY(iconScaleY)
					--end
				icon:ignoreAnchorPointForPosition(false)
		        icon:setAnchorPoint(ccp(0.5,0.5))
				if awardNum==1 then
					icon:setPosition(ccp(130+icon:getContentSize().width,spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==2 then
					icon:setPosition(ccp(170+(icon:getContentSize().width+45)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==3 then
					icon:setPosition(ccp(130+(icon:getContentSize().width+20)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				end
				icon:setIsSallow(false)
				icon:setTouchPriority(-(layerNum-1)*20-2)
		        spriteShapeInfor:addChild(icon,1)
				icon:setTag(k)
		
				local numLabel=GetTTFLabel("x"..v.num,25)
		        --numLabel:setColor(G_ColorGreen)
				numLabel:setAnchorPoint(ccp(1,0))
				numLabel:setPosition(icon:getContentSize().width-5,0)
				icon:addChild(numLabel,1)
				numLabel:setScaleX(1/iconScaleX)
				numLabel:setScaleY(1/iconScaleY)
			end
		end
	else
		for i=1,1,1 do
			local nameStr=nil
			local numLbStr=nil
			if i==1 then
				nameStr="item_baoxiang_04.png"
				numLbStr="×1"
			elseif i==2 then
				nameStr="RocketLv3.png"
				numLbStr="×1"
			elseif i==3 then
				nameStr="Icon_novicePacks.png"
				numLbStr="×1"
			end

			local spriteIcon = CCSprite:createWithSpriteFrameName("Icon_buff1.png");
			spriteIcon:setAnchorPoint(ccp(0.5,0.5));
			spriteIcon:setPosition(130+(spriteIcon:getContentSize().width+15)*(i-1),spriteShapeInfor:getContentSize().height/2+6);
			spriteShapeInfor:addChild(spriteIcon,2);
			local numLb=GetTTFLabel(numLbStr,20)
			numLb:setAnchorPoint(ccp(1,0));
			numLb:setPosition(ccp(spriteIcon:getContentSize().width-8,4));
			spriteIcon:addChild(numLb,2);
    
 		   	local sp=CCSprite:createWithSpriteFrameName(nameStr);
  		  	if i==1 or i==2 then
				local scale=100/sp:getContentSize().width
				sp:setScale(scale)
  		  	end
  		  	sp:setPosition(ccp(spriteIcon:getContentSize().width/2,spriteIcon:getContentSize().height/2))
  		  	spriteIcon:addChild(sp)
		end
	end


    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()


end

-- function popDialog:initSimpleEvaluate(parent,layerNum)
-- 	local function touchHandler()
-- 	end
-- 	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchHandler)
-- 	self.container=dialogBg
-- 	self.dialogLayer=CCLayer:create()
	
-- 	local size=CCSizeMake(550,400)
-- 	self.bgLayer=dialogBg
-- 	self.bgSize=size
-- 	self.bgLayer:setContentSize(size)

-- 	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
-- 	self.dialogLayer:addChild(self.bgLayer,2)
-- 	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
-- 	self.dialogLayer:setBSwallowsTouches(true)
	
-- 	local titleLb=GetTTFLabel(getlocal("dialog_title_prompt"),40)
-- 	titleLb:setAnchorPoint(ccp(0.5,0.5))
-- 	titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
-- 	dialogBg:addChild(titleLb)
-- 	local contentLb=GetTTFLabelWrap(getlocal("evaluate_content"),25,CCSize(size.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
-- 	contentLb:setAnchorPoint(ccp(0.5,0.5))
-- 	contentLb:setPosition(ccp(size.width/2,size.height/2))
-- 	dialogBg:addChild(contentLb)
	
-- 	--never
-- 	local function neverHandler()
-- 		PlayEffect(audioCfg.mouseClick)
-- 		CCUserDefault:sharedUserDefault():setIntegerForKey("evaluate_version"..G_Version,-1)
-- 		self:close()
-- 	end
-- 	local neverItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",neverHandler,2,getlocal("evaluate_never"),25)
-- 	local neverMenu=CCMenu:createWithItem(neverItem)
-- 	neverMenu:setPosition(ccp(size.width*5/6,60))
-- 	neverMenu:setTouchPriority(-(layerNum-1)*20-2)
-- 	dialogBg:addChild(neverMenu)

-- 	--later
-- 	local function laterHandler()
-- 		PlayEffect(audioCfg.mouseClick)
-- 		CCUserDefault:sharedUserDefault():setIntegerForKey("evaluate_version"..G_Version,playerVoApi:getPlayerLevel()+platCfg.platEvaluate[G_curPlatName()])
-- 		self:close()
-- 	end
-- 	local laterItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",laterHandler,2,getlocal("evaluate_later"),25)
-- 	local laterMenu=CCMenu:createWithItem(laterItem)
-- 	laterMenu:setPosition(ccp(size.width/2,60))
-- 	laterMenu:setTouchPriority(-(layerNum-1)*20-2)
-- 	dialogBg:addChild(laterMenu)

-- 	--now
-- 	local function nowHandler()
-- 		PlayEffect(audioCfg.mouseClick)
-- 		self:goEvaluate()
-- 		CCUserDefault:sharedUserDefault():setIntegerForKey("evaluate_version"..G_Version,-1)
-- 		self:close()
-- 	end
-- 	local nowItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",nowHandler,2,getlocal("evaluate_now"),25)
-- 	local nowMenu=CCMenu:createWithItem(nowItem)
-- 	nowMenu:setPosition(ccp(size.width/6,60))
-- 	nowMenu:setTouchPriority(-(layerNum-1)*20-2)
-- 	dialogBg:addChild(nowMenu)

-- 	self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchHandler)
-- 	self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
-- 	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
-- 	self.touchDialogBg:setContentSize(rect)
-- 	self.touchDialogBg:setOpacity(180)
-- 	self.touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
-- 	self.dialogLayer:addChild(self.touchDialogBg,1)
	
-- 	parent:addChild(self.dialogLayer,layerNum)
-- 	self.dialogLayer:setPosition(ccp(0,0))
-- end

function popDialog:goEvaluate()
	if G_isIOS() then
          if platCfg["platEvaluateUrl"][G_curPlatName()]~=nil then
              local updateUrl=platCfg["platEvaluateUrl"][G_curPlatName()]
              --local updateUrl=HttpRequestHelper:sendHttpRequest(upUrl,"")
              if updateUrl~=nil and updateUrl~="" then
                  local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps(updateUrl)
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
              end
          end
	  else
	      local updateCfgUrl=platCfg["platEvaluateUrl"][G_curPlatName()]
	      
	      --[[local updateUrl=nil
	      if   updateCfgUrl~=nil then
	        updateUrl=HttpRequestHelper:sendHttpRequest(updateCfgUrl,"")
	      end--]]
	      	local tmpTb={}
            tmpTb["action"]="openUrl"
            tmpTb["parms"]={}
            tmpTb["parms"]["url"]=G_getIsMustHttps(updateCfgUrl)
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
          
	end
end


function popDialog:checkIfBoxOpen()
	return self.isShow
end
function popDialog:setIsShow(value)
	self.isShow = value
end
-- 在线礼包奖励面板
function popDialog:createOnlinePackage(container,layerNum,award)
	if playerVoApi:checkIfGetAllOnlinePackage() == true then
		return
	end

	local td = self:new()
	td:initOnlinePackage(container,layerNum,award)
	self.isUseAmi = true -- self 此处的self代表的是popDialog自身的self,而不是td这个对象的，只有通过td的调用，方法内的self才是td的。
	td:setIsShow(true)
	return td
end

-- 新手大礼包
function popDialog:initNewGuid(parent,layerNum,title,desc,award)
    local function touchDialog()
          
    end

    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)


    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    dialogBg:setContentSize(CCSizeMake(600,450))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local function rightHandler2()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        -- if base.isNd==1 and G_getWeeTs(base.serverTime) ~= G_getWeeTs(playerVoApi:getRegdate()) and award==nil then
        --     popDialog:createPowerSurge(sceneGame,30,getlocal("powerSurgeTitle2"),getlocal("powerSurgeDesc2"),2)
        --     base.nextDay=1
        -- else
        --     if base.isNd==1 and award==nil then
        --         popDialog:createPowerSurge(sceneGame,30,getlocal("powerSurgeTitle"),getlocal("powerSurgeDesc"))
        --     end
        -- end
    end

    local function rightHandler()
    	if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
    		local jsonParams=base.efunLoginParms
    		if(jsonParams and jsonParams~="")then
    			local loginParams=G_Json.decode(jsonParams)
    			if(loginParams.ext1 and loginParams.ext1~="")then
                    CCUserDefault:sharedUserDefault():setStringForKey("hasShowFacebookLoginReward","1")
                    CCUserDefault:sharedUserDefault():flush()
    				local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if(ret==true)then
    					   require "luascript/script/config/gameconfig/friendCfg"
    					   local rewardCfg=friendCfg.loginReward.reward
    					   local reward=FormatItem(rewardCfg)
    					   for k,v in pairs(reward) do
    					       G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
    					   end
                        end
    				end
    				socketHelper:getFacebookReward("user",nil,nil,onRequestEnd)
    				self:close()
    				local function showRightHandler2()
        				-- if base.isNd==1 and G_getWeeTs(base.serverTime) ~= G_getWeeTs(playerVoApi:getRegdate()) and award==nil then
        				--     popDialog:createPowerSurge(sceneGame,30,getlocal("powerSurgeTitle2"),getlocal("powerSurgeDesc2"),2)
        				--     base.nextDay=1
        				-- else
        				--     if base.isNd==1 and award==nil then
        				--         popDialog:createPowerSurge(sceneGame,30,getlocal("powerSurgeTitle"),getlocal("powerSurgeDesc"))
        				--     end
        				-- end
    				end
    				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("friend_facebook_loginReward"),nil,2,nil,showRightHandler2)
    			else
    				rightHandler2()
    			end
    		else
    			rightHandler2()
    		end
    	else
    		rightHandler2()
    	end
    end
    
    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,getlocal("randomMoveIslandOK"),25)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2,10))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(rightMenu)
  
  	local spriteIcon
  	if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
  		spriteIcon = CCSprite:create("public/woman.png");
		local spScaleX=0.6
	    spriteIcon:setScaleX(spScaleX)
	    spriteIcon:setScaleY(0.7)
		spriteIcon:setFlipX(true)
	    spriteIcon:setPosition(-20+spriteIcon:getContentSize().width/2*spScaleX,dialogBg:getContentSize().height/2)
	else
		spriteIcon = CCSprite:createWithSpriteFrameName("GuideCharacter.png");
		spriteIcon:setAnchorPoint(ccp(0,0));
		spriteIcon:setPosition(-50,30)
	end
	self.container:addChild(spriteIcon,8)

	local spriteTitle = CCSprite:createWithSpriteFrameName("ShapeTank.png");
	spriteTitle:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle,2)

	local spriteTitle1 = CCSprite:createWithSpriteFrameName("ShapeGift.png");
	spriteTitle1:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle1:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle1,2)

	-- local spriteShapeAperture = CCSprite:createWithSpriteFrameName("ShapeAperture.png");
	-- spriteShapeAperture:setAnchorPoint(ccp(0.5,0.5));
	-- spriteShapeAperture:setPosition(dialogBg:getContentSize().width/2+100,dialogBg:getContentSize().height)
	-- self.container:addChild(spriteShapeAperture,1)


	-- local spriteShapeEagle = CCSprite:createWithSpriteFrameName("ShapeEagle.png");
	-- spriteShapeEagle:setAnchorPoint(ccp(0.5,0.5));
	-- spriteShapeEagle:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-spriteShapeEagle:getContentSize().height/2-60)
	-- self.container:addChild(spriteShapeEagle,2)


    local function shapeDiaTouch()
    
    end
    local capInSet = CCRect(130, 70, 1, 1)
    local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("ShapeDialog.png",capInSet,shapeDiaTouch);
	--local spriteShapeDialog = CCSprite:createWithSpriteFrameName("ShapeDialog.png");
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0.5));
    spriteShapeDialog:setContentSize(CCSizeMake(430,130));
	spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-90)
	self.container:addChild(spriteShapeDialog,2)

	--[[local spriteShapeDialog = CCSprite:createWithSpriteFrameName("ShapeDialog.png");
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0.5));
	spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+60,dialogBg:getContentSize().height-spriteShapeDialog:getContentSize().height/2-90)
	self.container:addChild(spriteShapeDialog,2)]]

	local spriteShapeInfor = CCSprite:createWithSpriteFrameName("ShapeInfor.png");
	spriteShapeInfor:setAnchorPoint(ccp(0.5,0));
	spriteShapeInfor:setPosition(dialogBg:getContentSize().width/2+60,30)
	self.container:addChild(spriteShapeInfor,2)

	local titleLb=GetTTFLabel(getlocal("award"),G_t4)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(spriteShapeInfor:getContentSize().width/2,spriteShapeInfor:getContentSize().height+17))
	spriteShapeInfor:addChild(titleLb,2)
	-- titleLb:setColor(G_ColorYellowPro)
  
	-- local titleDesLb=GetTTFLabel(getlocal("getLotItems"),26)
	local titleDesLb=GetTTFLabelWrap(getlocal("getLotItems"),G_t5,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	if desc then
		titleDesLb=GetTTFLabelWrap(desc,G_t5,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	else
		--titleDesLb:setColor(G_ColorYellowPro)
	end
	titleDesLb:setAnchorPoint(ccp(0.5,0.5))
	titleDesLb:setPosition(ccp(spriteShapeDialog:getContentSize().width/2+titleDesLb:getContentSize().width/2-275/2,spriteShapeDialog:getContentSize().height/2))
	spriteShapeDialog:addChild(titleDesLb,2)
  
	--if award then
	if title then
		local tLable=GetTTFLabel(title,G_t1)
		tLable:setAnchorPoint(ccp(0.5,0.5))
		tLable:setPosition(ccp(dialogBg:getContentSize().width/2-60,dialogBg:getContentSize().height-108))
		spriteShapeInfor:addChild(tLable,2)
		-- tLable:setColor(G_ColorYellowPro)
	end
	if titleLb then
		titleLb:setPosition(ccp(dialogBg:getContentSize().width/2-60,spriteShapeInfor:getContentSize().height+17))	
	end
	if spriteShapeAperture then
		spriteShapeAperture:setPosition(dialogBg:getContentSize().width/2-40,dialogBg:getContentSize().height)
	end
	if spriteShapeEagle then
		spriteShapeEagle:setPosition(dialogBg:getContentSize().width/2+20,dialogBg:getContentSize().height-spriteShapeEagle:getContentSize().height/2-60)
	end
	if spriteShapeDialog then
		spriteShapeDialog:setPosition(dialogBg:getContentSize().width/2+20,dialogBg:getContentSize().height-spriteShapeDialog:getContentSize().height/2-93)
	end
	if spriteShapeInfor then
		spriteShapeInfor:setPosition(dialogBg:getContentSize().width/2+30,30)
	end
	if award then
		local awardNum=SizeOfTable(award)
		local function showInfoHandler(hd,fn,idx)
			local item=award[idx]
			if item and item.name and item.pic and item.num and item.desc then
				require "luascript/script/componet/propInfoDialog"
                propInfoDialog:create(sceneGame,item,layerNum+1)
			end
		end
		for k,v in pairs(award) do
			if v and v.pic and v.num then
				local icon
				local pic=v.pic
				--local startIndex,endIndex=string.find(pic,"^rank(%d+).png$")
				local iconScaleX=1
				local iconScaleY=1
				--[[
				if startIndex~=nil and endIndex~=nil then
					icon=GetBgIcon(pic)
				else
				icon = CCSprite:createWithSpriteFrameName(pic)
				]]
				icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
				if icon:getContentSize().width>100 then
					iconScaleX=iconScaleX*100/150
					iconScaleY=iconScaleX*100/150
				end
				icon:setScaleX(iconScaleX)
				icon:setScaleY(iconScaleY)
					--end
				icon:ignoreAnchorPointForPosition(false)
		        icon:setAnchorPoint(ccp(0.5,0.5))
				if awardNum==1 then
					icon:setPosition(ccp(130+icon:getContentSize().width,spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==2 then
					icon:setPosition(ccp(170+(icon:getContentSize().width+45)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==3 then
					icon:setPosition(ccp(130+(icon:getContentSize().width+20)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				end
				icon:setIsSallow(false)
				icon:setTouchPriority(-(layerNum-1)*20-2)
		        spriteShapeInfor:addChild(icon,1)
				icon:setTag(k)
		
				local numLabel=GetTTFLabel("x"..v.num,25)
		        --numLabel:setColor(G_ColorGreen)
				numLabel:setAnchorPoint(ccp(1,0))
				numLabel:setPosition(icon:getContentSize().width-5,0)
				icon:addChild(numLabel,1)
				numLabel:setScaleX(1/iconScaleX)
				numLabel:setScaleY(1/iconScaleY)
			end
		end
	else
		for i=1,4,1 do
			local nameStr=nil
			local numLbStr=nil
			if i==1 then
				nameStr="TankLv3.png"
				numLbStr="×1"
			elseif i==2 then
				nameStr="RocketLv3.png"
				numLbStr="×1"
			elseif i==3 then
				nameStr="Icon_novicePacks.png"
				numLbStr="×1"
			elseif i==4 then
				nameStr="item_buff_peace2.png"
				numLbStr="×1"
			end

			local spriteIcon = CCSprite:createWithSpriteFrameName("Icon_buff1.png");
			spriteIcon:setAnchorPoint(ccp(0.5,0.5));
			spriteIcon:setPosition(110+(spriteIcon:getContentSize().width+8)*(i-1),spriteShapeInfor:getContentSize().height/2+6);
			spriteShapeInfor:addChild(spriteIcon,2);
			local numLb=GetTTFLabel(numLbStr,20)
			numLb:setAnchorPoint(ccp(1,0));
			numLb:setPosition(ccp(spriteIcon:getContentSize().width-8,4));
			spriteIcon:addChild(numLb,2);
    
 		   	local sp=CCSprite:createWithSpriteFrameName(nameStr);
  		  	if i==1 or i==2 then
				local scale=100/sp:getContentSize().width
				sp:setScale(scale)
  		  	end
  		  	sp:setPosition(ccp(spriteIcon:getContentSize().width/2,spriteIcon:getContentSize().height/2))
  		  	spriteIcon:addChild(sp)
		end
	end


    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()


end



-- 新手大礼包
function popDialog:initNewGuid2(parent,layerNum,title,desc,award)
    local function touchDialog()
          
    end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchDialog);
    dialogBg:setContentSize(CCSizeMake(600,490))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local function rightHandler2()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function rightHandler()
    	if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
    		local jsonParams=base.efunLoginParms
    		if(jsonParams and jsonParams~="")then
    			local loginParams=G_Json.decode(jsonParams)
    			if(loginParams.ext1 and loginParams.ext1~="")then
                    CCUserDefault:sharedUserDefault():setStringForKey("hasShowFacebookLoginReward","1")
                    CCUserDefault:sharedUserDefault():flush()
    				local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if(ret==true)then
    					   require "luascript/script/config/gameconfig/friendCfg"
    					   local rewardCfg=friendCfg.loginReward.reward
    					   local reward=FormatItem(rewardCfg)
    					   for k,v in pairs(reward) do
    					       G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
    					   end
                        end
    				end
    				socketHelper:getFacebookReward("user",nil,nil,onRequestEnd)
    				self:close()
    				local function showRightHandler2()
    				end
    				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("friend_facebook_loginReward"),nil,2,nil,showRightHandler2)
    			else
    				rightHandler2()
    			end
    		else
    			rightHandler2()
    		end
    	else
    		rightHandler2()
    	end
    end
    
    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,getlocal("randomMoveIslandOK"),25)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2,10))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    self.container:addChild(rightMenu)
  
  	local spriteIcon = CCSprite:create("public/optimize/storyGuidWoman.png")
	spriteIcon:setScale(0.92)
	spriteIcon:setAnchorPoint(ccp(0,0))
	spriteIcon:setPosition(-20,0)
	self.container:addChild(spriteIcon)

	-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acOpenYear.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local spriteTitle = CCSprite:createWithSpriteFrameName("openYear_award_title_bkg.png");
	spriteTitle:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle,2)

    local function shapeDiaTouch()
    
    end
    local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("ShapeDialog.png",CCRect(130, 70, 1, 1),shapeDiaTouch);
	spriteShapeDialog:setAnchorPoint(ccp(1,0.5));
    spriteShapeDialog:setContentSize(CCSizeMake(430,130));
    spriteShapeDialog:setPosition(dialogBg:getContentSize().width-20,dialogBg:getContentSize().height - 140 -spriteShapeDialog:getContentSize().height/2)
	self.container:addChild(spriteShapeDialog,2)

	local spriteShapeInfor = CCSprite:createWithSpriteFrameName("ShapeInfor.png");
	spriteShapeInfor:setAnchorPoint(ccp(1,0))
	spriteShapeInfor:setPosition(dialogBg:getContentSize().width,30)
	self.container:addChild(spriteShapeInfor,2)

	local titleLb=GetTTFLabel(getlocal("award"),28)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	spriteShapeInfor:addChild(titleLb,2)
	titleLb:setPosition(ccp(spriteShapeInfor:getContentSize().width/2,spriteShapeInfor:getContentSize().height+20))	
	titleLb:setColor(G_ColorYellow2)
  
	local titleDesLb=GetTTFLabelWrap(getlocal("getLotItems"),22,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	if desc then
		titleDesLb=GetTTFLabelWrap(desc,22,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	end
	titleDesLb:setAnchorPoint(ccp(0,0.5))
	titleDesLb:setPosition(ccp((spriteShapeDialog:getContentSize().width-titleDesLb:getContentSize().width)/2,spriteShapeDialog:getContentSize().height/2))
	spriteShapeDialog:addChild(titleDesLb)
  
	if title then
		local tLable=GetTTFLabel(title,30)
		tLable:setAnchorPoint(ccp(0.5,0.5))
		tLable:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-110))
		self.container:addChild(tLable,2)
		tLable:setColor(G_ColorYellow2)
	end
	if award then
		local awardNum=SizeOfTable(award)
		local function showInfoHandler(hd,fn,idx)
			local item=award[idx]
			if item and item.name and item.pic and item.num and item.desc then
				require "luascript/script/componet/propInfoDialog"
                propInfoDialog:create(sceneGame,item,layerNum+1)
			end
		end
		for k,v in pairs(award) do
			if v and v.pic and v.num then
				local icon
				local pic=v.pic
				local iconScaleX=1
				local iconScaleY=1
				icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
				if icon:getContentSize().width>100 then
					iconScaleX=iconScaleX*100/150
					iconScaleY=iconScaleX*100/150
				end
				icon:setScaleX(iconScaleX)
				icon:setScaleY(iconScaleY)
				icon:ignoreAnchorPointForPosition(false)
		        icon:setAnchorPoint(ccp(0.5,0.5))
				if awardNum==1 then
					icon:setPosition(ccp(130+icon:getContentSize().width,spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==2 then
					icon:setPosition(ccp(170+(icon:getContentSize().width+45)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				elseif awardNum==3 then
					icon:setPosition(ccp(130+(icon:getContentSize().width+20)*(k-1),spriteShapeInfor:getContentSize().height/2+6))
				end
				icon:setIsSallow(false)
				icon:setTouchPriority(-(layerNum-1)*20-2)
		        spriteShapeInfor:addChild(icon,1)
				icon:setTag(k)
		
				local numLabel=GetTTFLabel("x"..v.num,25)
				numLabel:setAnchorPoint(ccp(1,0))
				numLabel:setPosition(icon:getContentSize().width-5,0)
				icon:addChild(numLabel,1)
				numLabel:setScaleX(1/iconScaleX)
				numLabel:setScaleY(1/iconScaleY)
			end
		end
	else
		for i=1,4,1 do
			local nameStr=nil
			local numLbStr=nil
			if i==1 then
				nameStr="TankLv3.png"
				numLbStr="×1"
			elseif i==2 then
				nameStr="RocketLv3.png"
				numLbStr="×1"
			elseif i==3 then
				nameStr="Icon_novicePacks.png"
				numLbStr="×1"
			elseif i==4 then
				nameStr="item_buff_peace2.png"
				numLbStr="×1"
			end

			local spriteIcon = CCSprite:createWithSpriteFrameName("Icon_buff1.png");
			spriteIcon:setAnchorPoint(ccp(0.5,0.5));
			spriteIcon:setPosition(110+100*(i-1),spriteShapeInfor:getContentSize().height/2+6);
			spriteShapeInfor:addChild(spriteIcon,2);
			local numLb=GetTTFLabel(numLbStr,20)
			numLb:setAnchorPoint(ccp(1,0));
			numLb:setPosition(ccp(spriteIcon:getContentSize().width-8,4));
			spriteIcon:addChild(numLb,2);
    
 		   	local sp=CCSprite:createWithSpriteFrameName(nameStr)
			local scale=90/sp:getContentSize().width
			sp:setScale(scale)

  		  	sp:setPosition(ccp(spriteIcon:getContentSize().width/2,spriteIcon:getContentSize().height/2))
  		  	spriteIcon:addChild(sp)
  		  	spriteIcon:setOpacity(0)
		end
	end

    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()
end

-- 明日战力暴增
function popDialog:initPowerSurge(parent,layerNum,title,desc,award)
    G_ap("public/aczlbz")
    self.container=G_addSp(sceneGame, ccp(G_SW*0.5,G_SH*0.5+100), "ac_zlbz_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=layerNum+1})
    G_addLb(self.container, ccp(G_getW(self.container)*0.5,135), title, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

    local function touchDialog()
    end
    
    local capInSet1 = CCRect(10, 10, 1, 1)
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local function rightHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if award==2 then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then

                    mainUI:showAct()
                    if platCfg.platBeimeiNewGuide[G_curPlatName()]==nil then
                        if dailyVoApi:isFreeByType(1) and newGuidMgr:isNewGuiding()==false then       
                            if G_isIOS()==true then
                            	if base.harmonyversion == 1 then
							        require "luascript/script/game/scene/gamedialog/dailyDialogForHarmony"
							        local dd = dailyDialogForHarmony:new()
							        local tbArr={getlocal("harmony_lotteryCommon"),getlocal("harmony_lotterySenior")}
							        local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("harmony_daily_scene_title"),true,3)
							        sceneGame:addChild(vd,3)
							    elseif G_getBHVersion() ==2 or G_isKakao() == true then--版号版本或韩国平台直接是奖品兑换
                            		require "luascript/script/game/scene/gamedialog/dailyTwoDialog"
                                    local dd = dailyTwoDialog:new()
								    local dailyTwo = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dailyUseIt"),true,3);
								    sceneGame:addChild(dailyTwo,3);
								else
									require "luascript/script/game/scene/gamedialog/dailyDialog"
								    local dd = dailyDialog:new()
								  	local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
								    local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("daily_scene_title"),true,3);
								    sceneGame:addChild(vd,3);  
								end                          
                                mainUI.m_isShowDaily=true

                            end
                        end
                    end
                    
                    --G_showNumberChange(sData.data.oldfc,sData.data.newfc)
                    
                    --由中级战列舰*30，中级潜艇*20，中级护卫舰*10，中级航母*10
				    --修改为：重型战列舰*20，重型潜艇*20，中级护卫舰*10，中级航母*10
                    local awardTb = {
                    -- {pic=tankCfg[10002].icon,name=getlocal(tankCfg[10002].name),num=30},
                    -- {pic=tankCfg[10012].icon,name=getlocal(tankCfg[10012].name),num=20},
                    {pic=tankCfg[10003].icon,name=getlocal(tankCfg[10003].name),num=20},
                    {pic=tankCfg[10013].icon,name=getlocal(tankCfg[10013].name),num=20},
                    {pic=tankCfg[10022].icon,name=getlocal(tankCfg[10022].name),num=10},
                    {pic=tankCfg[10032].icon,name=getlocal(tankCfg[10032].name),num=10},
                    }
                    G_showRewardTip(awardTb)

                        -- local name1=getlocal(tankCfg[10002].name).."*30"
                        -- local name2=getlocal(tankCfg[10012].name).."*20"
                        -- local name3=getlocal(tankCfg[10022].name).."*10"
                        -- local name4=getlocal(tankCfg[10032].name).."*10"
                        -- local award=name1..name2..name3..name4
                        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),award,30)
                end

            end
            socketHelper:userNextdayReward(callback)
        else
            local menuItem=mainUI.m_functionBtnTb["b1"]
            if(menuItem~=nil)then
                G_addFlicker(menuItem,2,2)
            end
        end
    end
    local buttonStr
    if award==2 then
        buttonStr=getlocal("daily_scene_get")
    else
        buttonStr=getlocal("randomMoveIslandOK")
    end

    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,buttonStr,G_t8)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(self.container:getContentSize().width/2,-60))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    self.container:addChild(rightMenu)
    
    --由中级战列舰*30，中级潜艇*20，中级护卫舰*10，中级航母*10
    --修改为：重型战列舰*20，重型潜艇*20，中级护卫舰*10，中级航母*10
    for i=1,4,1 do
        local nameStr=nil
        local numLbStr=nil
        if i==1 then
            nameStr="TankLv3.png"--"TankLv2.png"
            numLbStr="×20"--"×30"
        elseif i==2 then
            nameStr="WeaponLv3.png"--"WeaponLv2.png"
            numLbStr="×20"
        elseif i==3 then
            nameStr="ArtilleryLv2.png"
            numLbStr="×10"
        elseif i==4 then
            nameStr="RocketLv2.png"
            numLbStr="×10"
        end

        local scale=0.7
        local spriteIcon = CCSprite:createWithSpriteFrameName("Icon_buff1.png");
        spriteIcon:setScale(scale)
        spriteIcon:setAnchorPoint(ccp(0.5,0.5));
        spriteIcon:setPosition(183+(G_getW(spriteIcon)*scale+26)*(i-1)-i,65);
        self.container:addChild(spriteIcon,2);
        local numLb=GetTTFLabel(numLbStr,G_t11)
        numLb:setAnchorPoint(ccp(1,0));
        numLb:setPosition(ccp(spriteIcon:getContentSize().width-8,4));
        spriteIcon:addChild(numLb,2);

        local sp=CCSprite:createWithSpriteFrameName(nameStr);
        local scale=100/sp:getContentSize().width
        sp:setScale(scale)
        sp:setPosition(G_getW(spriteIcon)*0.5, G_getH(spriteIcon)*0.5)
        spriteIcon:addChild(sp)
    end

    self:show()

end

-- 明日战力暴增
function popDialog:initPowerSurge2(parent,layerNum,title,desc,award)
    local function touchDialog()
          
    end

    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)


    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",capInSet,touchDialog);
    dialogBg:setContentSize(CCSizeMake(600,540))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum);
    
    local function rightHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if award==2 then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then

                    mainUI:showAct()
                    if platCfg.platBeimeiNewGuide[G_curPlatName()]==nil then
                        if dailyVoApi:isFreeByType(1) and newGuidMgr:isNewGuiding()==false then       
                            if G_isIOS()==true then
                            	if base.harmonyversion == 1 then
							        require "luascript/script/game/scene/gamedialog/dailyDialogForHarmony"
							        local dd = dailyDialogForHarmony:new()
							        local tbArr={getlocal("harmony_lotteryCommon"),getlocal("harmony_lotterySenior")}
							        local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("harmony_daily_scene_title"),true,3)
							        sceneGame:addChild(vd,3)
							    elseif G_getBHVersion() ==2 or G_isKakao() == true then--版号版本或韩国平台直接是奖品兑换
                            		require "luascript/script/game/scene/gamedialog/dailyTwoDialog"
                                    local dd = dailyTwoDialog:new()
								    local dailyTwo = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dailyUseIt"),true,3);
								    sceneGame:addChild(dailyTwo,3);
								else
									require "luascript/script/game/scene/gamedialog/dailyDialog"
								    local dd = dailyDialog:new()
								  	local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
								    local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("daily_scene_title"),true,3);
								    sceneGame:addChild(vd,3);  
								end                          
                                mainUI.m_isShowDaily=true

                            end
                        end
                    end
                    
                    --G_showNumberChange(sData.data.oldfc,sData.data.newfc)
                    

                    --由中级战列舰*30，中级潜艇*20，中级护卫舰*10，中级航母*10
			        --修改为：重型战列舰*20，重型潜艇*20，中级护卫舰*10，中级航母*10
                    local awardTb = {
                    -- {pic=tankCfg[10002].icon,name=getlocal(tankCfg[10002].name),num=30},
                    {pic=tankCfg[10003].icon,name=getlocal(tankCfg[10003].name),num=20},
                    -- {pic=tankCfg[10012].icon,name=getlocal(tankCfg[10012].name),num=20},
                    {pic=tankCfg[10013].icon,name=getlocal(tankCfg[10013].name),num=20},
                    {pic=tankCfg[10022].icon,name=getlocal(tankCfg[10022].name),num=10},
                    {pic=tankCfg[10032].icon,name=getlocal(tankCfg[10032].name),num=10},
                    }
                    G_showRewardTip(awardTb)

                        -- local name1=getlocal(tankCfg[10002].name).."*30"
                        -- local name2=getlocal(tankCfg[10012].name).."*20"
                        -- local name3=getlocal(tankCfg[10022].name).."*10"
                        -- local name4=getlocal(tankCfg[10032].name).."*10"
                        -- local award=name1..name2..name3..name4
                        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),award,30)
                end

            end
            socketHelper:userNextdayReward(callback)
        else
            local menuItem=mainUI.m_functionBtnTb["b1"]
            if(menuItem~=nil)then
                G_addFlicker(menuItem,2,2)
            end
        end
    end
    local buttonStr
    if award==2 then
        buttonStr=getlocal("daily_scene_get")
    else
        buttonStr=getlocal("randomMoveIslandOK")
    end

    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,buttonStr,25)
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2,10))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    self.container:addChild(rightMenu,1)
  
	local spriteIcon = CCSprite:create("public/optimize/storyGuidWoman.png")
	spriteIcon:setScale(0.92)
	spriteIcon:setAnchorPoint(ccp(0,0))
	spriteIcon:setPosition(-20,0)
	self.container:addChild(spriteIcon)

	-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acOpenYear.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	local spriteTitle = CCSprite:createWithSpriteFrameName("openYear_award_title_bkg.png");
	spriteTitle:setAnchorPoint(ccp(0.5,0.5));
	spriteTitle:setPosition(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height)
	self.container:addChild(spriteTitle,2)


	local tLable=GetTTFLabel(title,30)
	tLable:setAnchorPoint(ccp(0.5,0.5))
	tLable:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-105))
	self.container:addChild(tLable,3)
	tLable:setColor(G_ColorYellow2)
    
    local function shapeDiaTouch()
    
    end
    local capInSet = CCRect(130, 70, 1, 1)
    local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("ShapeDialog.png",capInSet,shapeDiaTouch);
	spriteShapeDialog:setAnchorPoint(ccp(1,0));
    spriteShapeDialog:setContentSize(CCSizeMake(430,180))
	spriteShapeDialog:setPosition(dialogBg:getContentSize().width-20,208)
	self.container:addChild(spriteShapeDialog,4)


	local titleDesLb=GetTTFLabelWrap(desc,22,CCSizeMake(310, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	titleDesLb:setAnchorPoint(ccp(0,0.5))
	titleDesLb:setPosition(ccp((spriteShapeDialog:getContentSize().width-titleDesLb:getContentSize().width)/2,spriteShapeDialog:getContentSize().height/2))
	spriteShapeDialog:addChild(titleDesLb,1)
  

	local spriteShapeInfor = CCSprite:createWithSpriteFrameName("ShapeInfor.png");
	spriteShapeInfor:setAnchorPoint(ccp(1,0));
	spriteShapeInfor:setPosition(dialogBg:getContentSize().width,30)
	self.container:addChild(spriteShapeInfor,5)


	local titleLb=GetTTFLabel(getlocal("powerSurgeHelp"),30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(spriteShapeInfor:getContentSize().width/2,spriteShapeInfor:getContentSize().height+20))	
	spriteShapeInfor:addChild(titleLb,2)
	titleLb:setColor(G_ColorYellow2)

    for i=1,4,1 do
        local nameStr=nil
        local numLbStr=nil
        --由中级战列舰*30，中级潜艇*20，中级护卫舰*10，中级航母*10
        --修改为：重型战列舰*20，重型潜艇*20，中级护卫舰*10，中级航母*10
        if i==1 then
            nameStr="TankLv3.png"--"TankLv2.png"
            numLbStr="×20"--"×30"
        elseif i==2 then
            nameStr="WeaponLv3.png"--"WeaponLv2.png"
            numLbStr="×20"
        elseif i==3 then
            nameStr="ArtilleryLv2.png"
            numLbStr="×10"
        elseif i==4 then
            nameStr="RocketLv2.png"
            numLbStr="×10"
        end

        local spriteIcon = CCSprite:createWithSpriteFrameName("Icon_buff1.png");
        spriteIcon:setAnchorPoint(ccp(0.5,0.5));
        spriteIcon:setPosition(90+(spriteIcon:getContentSize().width + 5)*(i-1),spriteShapeInfor:getContentSize().height/2+6);
        spriteShapeInfor:addChild(spriteIcon,2);
        spriteIcon:setOpacity(0)

        local numLb=GetTTFLabel(numLbStr,20)
        numLb:setAnchorPoint(ccp(1,0));
        numLb:setPosition(ccp(spriteIcon:getContentSize().width-8,4));
        spriteIcon:addChild(numLb,2);

        local sp=CCSprite:createWithSpriteFrameName(nameStr);
        local scale=95/sp:getContentSize().width
        sp:setScale(scale)
        sp:setPosition(ccp(spriteIcon:getContentSize().width/2,spriteIcon:getContentSize().height/2))
        spriteIcon:addChild(sp)
    end


    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()

end

-- 在线礼包奖励面板
function popDialog:initOnlinePackage(parent, layerNum, award)

	base:addNeedRefresh(self)
	self.startTick = true

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg15.png",CCRect(0, 65, 540, 10),function()end);
    local bgSize = CCSizeMake(540,400)
    dialogBg:setContentSize(bgSize)
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum)
    
	local tLable=GetTTFLabel(getlocal("onlinePackage_title"),G_t4)
	tLable:setAnchorPoint(ccp(0.5,0.5))
	tLable:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-23))
	tLable:setColor(ccc3(255,144,110))
	dialogBg:addChild(tLable,2)

	local jpgBgSp
	if G_VisibleSizeHeight>960 then
		-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		jpgBgSp = CCSprite:create("public/onlineReward_top.png")
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	else
		jpgBgSp = CCSprite:create("public/onlineReward_top.png")
	end
    jpgBgSp:setAnchorPoint(ccp(0.5, 0))
    jpgBgSp:setPosition(bgSize.width/2,bgSize.height-3)
    dialogBg:addChild(jpgBgSp)

	local function close()
        PlayEffect(audioCfg.mouseClick)    
        self:close()
        G_rj("public/onlineReward_top.png")
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn3.png",close)
    closeBtnItem:setPosition(bgSize.width-30,bgSize.height-25)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(0,0)
    dialogBg:addChild(closeBtn)


	local dLable=GetTTFLabelWrap(getlocal("onlinePackage_next_title"),G_getLS(G_t4, 18),CCSizeMake(dialogBg:getContentSize().width/2-25, 0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
	dLable:setAnchorPoint(ccp(1,0.5))
	dLable:setPosition(ccp(dialogBg:getContentSize().width/2-4,dialogBg:getContentSize().height-95))
	dLable:setColor(G_ColorWhite)
	dialogBg:addChild(dLable,3)
    
    local showTime = GetTimeForItemStrState(playerVoApi:getLastNeedOnlineTime())
    local timeLable=GetTTFLabel(tostring(showTime),G_t9)
	timeLable:setAnchorPoint(ccp(0,0.5))
	timeLable:setPosition(dLable:getPositionX()+8,dLable:getPositionY())
	dialogBg:addChild(timeLable)
	-- timeLable:setColor(G_ColorYellowPro)

    -- 奖励背景条

    local spriteShapeInfor = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg16.png",CCRect(9,9,2,2),function()end)
    spriteShapeInfor:setContentSize(CCSizeMake(514,170))
    spriteShapeInfor:setTouchPriority(-(layerNum-1)*20-2)
	spriteShapeInfor:setAnchorPoint(ccp(0.5,1))
	spriteShapeInfor:setPosition(dialogBg:getContentSize().width/2,dLable:getPositionY()-dLable:getContentSize().height/2-25)
	self.container:addChild(spriteShapeInfor,2)
    
	-- 显示奖励图标
	local infoCenter = spriteShapeInfor:getContentSize().height/2
    local award = FormatItem(playerVoApi:getOnlineAward(), true) -- 需要根据阶段动态获取
    local oneLen = 120
    local posXTb = G_getIconSequencePosx(2,oneLen,spriteShapeInfor:getContentSize().width/2,#award)
    if award ~= nil then
       for k,v in pairs(award) do
	        local icon, iconScale = G_getItemIcon(v, 90, true, layerNum,nil,nil,nil,nil,nil,true,90)
	        icon:ignoreAnchorPointForPosition(false)
	        icon:setAnchorPoint(ccp(0.5,0.5))
	        icon:setIsSallow(false)
	        icon:setTouchPriority(-(layerNum-1)*20-3)
	        icon:setPosition(posXTb[k], infoCenter)
		    spriteShapeInfor:addChild(icon,1)
	        icon:setTag(k)
        end
    end

    self.updateOnline = {timeLable = timeLable, layerNum =layerNum} -- 要更新的东西
    self:updateOnlineBtn()

	self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()
end

function popDialog:updateOnlineBtn()
	if self.updateOnline == nil or self.updateOnline.layerNum == nil or self.container == nil then
		return
	end

	local function rightHandler()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        if playerVoApi:getLastNeedOnlineTime() == 0 then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                	  local reward = FormatItem(playerVoApi:getOnlineAward(), true)
			          for k,v in pairs(reward) do
			            G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
			          end
			          G_showRewardTip(reward,true)

                	  playerVoApi:afterGetOnlinePackageAward()
                end

            end
            local needTime = playerVoApi:getOnLinePackageNeedTime()
            if needTime ~= -1 then
            	socketHelper:getOnlinePackage(needTime, callback)
            end 
        end
    end
    local buttonStr
    local rightItem
    local btnFlag
    if playerVoApi:getLastNeedOnlineTime() == 0 then
        buttonStr=getlocal("daily_scene_get")
        rightItem=GetButtonItem6("newUI_btn8.png",rightHandler,buttonStr,26)
        btnFlag = 0
    else
        buttonStr=getlocal("randomMoveIslandOK")
        rightItem=GetButtonItem6("newUI_btn7.png",rightHandler,buttonStr,26)
        btnFlag = 1
    end
    self.updateOnline.btnFlag = btnFlag
    local layerNum = self.updateOnline.layerNum
    local rightMenu=CCMenu:createWithItem(rightItem);
    rightMenu:setPosition(ccp(self.container:getContentSize().width/2,50))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3);
    self.container:addChild(rightMenu,5)
    rightItem:setScale(0.82)
end

function popDialog:updateOnlinePackage()
	if playerVoApi:checkIfGetAllOnlinePackage() == false and self.updateOnline ~= nil then
		local timeLable = self.updateOnline.timeLable
		local btnFlag = self.updateOnline.btnFlag
		if playerVoApi:getLastNeedOnlineTime() == 0 and btnFlag ~= 0 then
           self:updateOnlineBtn()
        end
        -- local showTime = G_getTimeStr(playerVoApi:getLastNeedOnlineTime())
        local showTime = GetTimeForItemStrState(playerVoApi:getLastNeedOnlineTime())
        timeLable:setString(tostring(showTime))
    end
end


-- 公告
function popDialog:initNote(parent,layerNum,title,desc,settingsKey,settingsValue)
    local function touchDialog()   
    end

    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(130, 50, 1, 1)
    local capInSet1 = CCRect(10, 10, 1, 1)


    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),touchDialog)
    dialogBg:setContentSize(CCSizeMake(600,820))
    self.container=dialogBg
    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",capInSet1,touchDialog)
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    self.touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum)

    local tLable=GetTTFLabel(getlocal("note"),40)
	tLable:setAnchorPoint(ccp(0.5,0.5))
	tLable:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-tLable:getContentSize().height/2-25))
	dialogBg:addChild(tLable)

	local titleLb=GetTTFLabel(title,30)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(dialogBg:getContentSize().width/2,dialogBg:getContentSize().height-120))
	dialogBg:addChild(titleLb)
	titleLb:setColor(G_ColorYellowPro)

	local textSize = 26
	local function getcellhight()
	    local msg=desc
	    while string.find(msg,"\\n")~=nil do
	      local startIdx,endIdx=string.find(msg,"\\n")
	      msg=string.sub(msg,1,startIdx-1).."\n"..string.sub(msg,endIdx+1)
	    end

	    local isHasUrl=false
	    local messageTb={}
	    local strLen=string.len(msg)
	    local wz=msg
	    local endMsg=""
	    while string.find(wz,"#(.-)#")~=nil do
	      isHasUrl=true
	      local startIdx,endIdx=string.find(wz,"#(.-)#")

	      local firstStr=""
	      local endStr=""
	      if startIdx>1 then
	        firstStr=string.sub(wz,1,startIdx-1)
	      end
	      if endIdx<strLen then
	        endStr=string.sub(wz,endIdx+1)
	      end
	      if endIdx-startIdx>1 then
	        local newKey=string.sub(wz,startIdx+1,endIdx-1)
	        table.insert(messageTb,{firstStr,0})
	        table.insert(messageTb,{newKey,1})
	      end
	      wz=endStr
	      endMsg=endStr
	    end
	    if endMsg and endMsg~="" then
	      table.insert(messageTb,{endMsg,0})
	    end

	    local height1=0
	    if isHasUrl==true and messageTb and SizeOfTable(messageTb)>0 then
	      for k,v in pairs(messageTb) do
	        local msgStr=v[1]
	        local isUrl=v[2]
	        if isUrl and isUrl==1 then
	          local function jumpToHandler()
	          end
	          local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	          local meunItem = CCMenuItemLabel:create(contentLabel)
	          height1=height1+meunItem:getContentSize().height
	        else
	          local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	          height1=height1+contentLabel:getContentSize().height
	        end
	      end
	    else
	      local contentLabel=GetTTFLabelWrap(msg,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	      height1=contentLabel:getContentSize().height
	    end
	    return height1 + 100
	end

    local cellHeight = getcellhight()

	local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(560, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            -- local textSize = 26

            local msg = desc
		    while string.find(msg,"\\n")~=nil do
		      local startIdx,endIdx=string.find(msg,"\\n")
		      msg=string.sub(msg,1,startIdx-1).."\n"..string.sub(msg,endIdx+1)
		    end

		    local isHasUrl=false
		    local messageTb={}

		    local strLen=string.len(msg)      
		    local wz=msg
		    local endMsg=""
		    while string.find(wz,"#(.-)#")~=nil do
		      isHasUrl=true
		      local startIdx,endIdx=string.find(wz,"#(.-)#")
		      local firstStr=""
		      local endStr=""
		      if startIdx>1 then
		        firstStr=string.sub(wz,1,startIdx-1)
		      end
		      if endIdx<strLen then
		        endStr=string.sub(wz,endIdx+1)
		      end
		      if endIdx-startIdx>1 then
		        local newKey=string.sub(wz,startIdx+1,endIdx-1)
		        table.insert(messageTb,{firstStr,0})
		        table.insert(messageTb,{newKey,1})
		      end
		      wz=endStr
		      endMsg=endStr
		    end
		    if endMsg and endMsg~="" then
		      table.insert(messageTb,{endMsg,0})
		    end
		    local posY=cellHeight - 5
		    if isHasUrl==true and messageTb and SizeOfTable(messageTb)>0 then
		      for k,v in pairs(messageTb) do
		        local msgStr=v[1]
		        local isUrl=v[2]
		        if isUrl and isUrl==1 then
		            local function jumpToHandler()
		                local tmpTb={}
		                tmpTb["action"]="openUrl"
		                tmpTb["parms"]={}
		                tmpTb["parms"]["url"]=G_getIsMustHttps(msgStr)
		                local cjson=G_Json.encode(tmpTb)
		                G_accessCPlusFunction(cjson)
		            end
		            local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		            contentLabel:setColor(G_ColorOrange2)
		            local meunItem = CCMenuItemLabel:create(contentLabel)
		            meunItem:setAnchorPoint(ccp(0,1))
		            meunItem:registerScriptTapHandler(jumpToHandler)
		            local menu = CCMenu:createWithItem(meunItem)
		            menu:setTouchPriority(-(layerNum-1)*20-4)
		            menu:setAnchorPoint(ccp(0,1))
		            menu:setPosition(5,posY)
		            cell:addChild(menu,2)
		            posY=posY-meunItem:getContentSize().height
		        else
		          local contentLabel=GetTTFLabelWrap(msgStr,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		          contentLabel:setAnchorPoint(ccp(0,1))
		          contentLabel:setPosition(ccp(5,posY))
		          cell:addChild(contentLabel,2)
		          posY=posY-contentLabel:getContentSize().height
		        end
		      end
		    else
		      local contentLabel=GetTTFLabelWrap(msg,25,CCSizeMake(textSize*23,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		      contentLabel:setAnchorPoint(ccp(0,1))
		      contentLabel:setPosition(ccp(5,posY))
		      cell:addChild(contentLabel,2)
		    end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local function callBack(...)
        return eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(560, 520),nil)
    dialogBg:addChild(tv)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(20)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(20,150))

    local checkIcon = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")--BtnCheck.png

    local function checkClick(hd,fn,idx)
        if checkIcon:isVisible()==true then
         	checkIcon:setVisible(false)
        else
         	checkIcon:setVisible(true)
        end
    end
    local checkBg = LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",checkClick)--BtnCheckBg.png
    checkBg:setAnchorPoint(ccp(0,0.5))
    checkBg:setTouchPriority(-(layerNum-1)*20-4)
    checkBg:setPosition(ccp(20,90+checkBg:getContentSize().height/2))
    dialogBg:addChild(checkBg)

    checkIcon:setPosition(getCenterPoint(checkBg))
    checkBg:addChild(checkIcon)
    local statueVisible = true
    if settingsValue == "" or tonumber(settingsValue) ~= G_getWeeTs(base.serverTime)then
	    checkIcon:setVisible(false)
	    statueVisible = false
	end



    local checkLb=GetTTFLabelWrap(getlocal("noteShow"),20,CCSizeMake(490,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	checkLb:setAnchorPoint(ccp(0,0.5))
	checkLb:setPosition(80,90+checkBg:getContentSize().height/2)
	dialogBg:addChild(checkLb)
	checkLb:setColor(G_ColorYellowPro)
    
    local function rightHandler()
    	local nowStatue = checkIcon:isVisible()
        local newSettingsValue
        if statueVisible ~=  nowStatue then
	    	if nowStatue == true then
	         	newSettingsValue = G_getWeeTs(base.serverTime)
	        else
	         	newSettingsValue = ""
	        end
	    end

        if settingsKey and newSettingsValue ~= nil then
        	print("newSettingsValue: ", newSettingsValue)
	        CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,newSettingsValue)
		    CCUserDefault:sharedUserDefault():flush()
		end

        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    
    local rightItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rightHandler,2,getlocal("randomMoveIslandOK"),25)
    local rightMenu=CCMenu:createWithItem(rightItem)
    rightMenu:setPosition(ccp(dialogBg:getContentSize().width/2,50))
    rightMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(rightMenu)
  
    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()
end


-- 版本迁移提示面板(isNewVersion 当前版本是否是新版本 isEnforce 是否是强制更新)
function popDialog:initVersionMigrate(parent,layerNum,isNewVersion,isEnforce)
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banbenImage.plist")
    local function closePanel(  )
    	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/banbenImage.plist")
	    CCTextureCache:sharedTextureCache():removeTextureForKey("public/banbenImage.pvr.ccz")
        self:close()
    end
    local function nilFun()
    end
    local dialogBgWidth = 600
    local dialogBgCenterX = 300

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFun)
    dialogBg:setContentSize(CCSizeMake(dialogBgWidth,700))
    self.container=dialogBg

    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFun)
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum)


    local reward = {}--{u={{honors=50,index=1}},p={{p19=1,index=2},{p47=1,index=3},{p31=1,index=4},{p2=1,index=5},}}
    if playerCfg.back then
        if playerCfg.back.backReward and playerCfg.back.backReward.reward then
            reward = playerCfg.back.backReward.reward
        end
    end
    local award=FormatItem(reward) or {}

    
    local statY = 60
    local bottomMenu = CCMenu:create()
    local function rightHandler()
        PlayEffect(audioCfg.mouseClick)
        if isNewVersion==true then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    base.versionMigrateFlag = 2
                    local getReward = FormatItem(sData.data.reward)
                    for k,v in pairs(getReward) do
						G_addPlayerAward(v.type,v.key,v.id,v.num)
					end
                    G_showRewardTip(getReward)     
                end
            end
            socketHelper:getNewVersionReward(callback)
            closePanel()
        else
            local tmpTb={}
	        tmpTb["action"]="openUrl"
	        tmpTb["parms"]={}
	        tmpTb["parms"]["url"]="https://itunes.apple.com/cn/app/id1181296480?mt=8"
	        local cjson=G_Json.encode(tmpTb)
	        G_accessCPlusFunction(cjson)
        end
    end
    local buttonStr,rewardStr,descStr
    if isNewVersion==true then
        buttonStr=getlocal("daily_scene_get")
        rewardStr = getlocal("banben_reloadRewardGet")
        descStr = getlocal("banben_msg_new")
    else
        buttonStr=getlocal("banben_reload")
        rewardStr = getlocal("banben_reloadReward")
        descStr = getlocal("banben_msg_old")
        if isEnforce ~= true then
	        local function gameHandler( ... )
		    	PlayEffect(audioCfg.mouseClick)
		    	local function onConfirm( ... )
		    		closePanel()
		    	end
		        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("banben_gameBtnTip"),nil,layerNum+1)
		    end
		    local gameItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gameHandler,2,getlocal("banben_gameBtnTxt"),25)
		    bottomMenu:addChild(gameItem)
		end
    end

    local rightItem=GetButtonItem("banben_btn.png","banben_btnDown.png","banben_btnDown.png",rightHandler,2,buttonStr,25)
    bottomMenu:addChild(rightItem)
    bottomMenu:alignItemsHorizontallyWithPadding(30)
    bottomMenu:setPosition(ccp(dialogBgCenterX,statY))
    bottomMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(bottomMenu)

    statY = statY + 50
    

    if award ~= nil then
        local len = SizeOfTable(award)
        local iconSize = 90
        local rewardTv
        local tvWidth = 120 * len
        local moveF = false
        if tvWidth > dialogBg:getContentSize().width - 40 then
            tvWidth = dialogBg:getContentSize().width - 40
            moveF = true
        end
	    local function eventHandler(handler,fn,idx,cel)
		    if fn=="numberOfCellsInTableView" then     
		        return len
		    elseif fn=="tableCellSizeForIndex" then
		        return  CCSizeMake(120,iconSize)
		    elseif fn=="tableCellAtIndex" then
		        local cell=CCTableViewCell:new()
		        cell:autorelease()
		        local function isShowInfo()

		        end
				local icon = G_getItemIcon(award[idx+1],iconSize,true,layerNum,rewardTv,nil,nil,nil,nil,true)
		        icon:ignoreAnchorPointForPosition(false)
		        icon:setAnchorPoint(ccp(0.5,0.5))
		        icon:setPosition(ccp(60,iconSize/2))
		        icon:setIsSallow(false)
		        icon:setTouchPriority(-(layerNum-1)*20-2)
		        cell:addChild(icon)
		        icon:setTag(idx+1)
		        return cell
		    elseif fn=="ccTouchBegan" then
		        isTvMoved=false
		        return true
		    elseif fn=="ccTouchMoved" then
		        isTvMoved=true
		    elseif fn=="ccTouchEnded"  then
		       
		    end
		end
	    local function callback( ... )
	        return eventHandler(...)
	    end
	    local hd=LuaEventHandler:createHandler(callback)
	    rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(tvWidth,iconSize+20),nil)
	    rewardTv:setPosition(ccp((dialogBg:getContentSize().width - tvWidth)/2,statY))
	    if moveF == true then
		    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
		end
	    dialogBg:addChild(rewardTv,2)
	    rewardTv:setMaxDisToBottomOrTop(120)

	    local leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFun)
	    leftMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth)/2,iconSize+20))
	    leftMask:setAnchorPoint(ccp(1,0))
	    leftMask:setPosition(dialogBg:getContentSize().width/2 - tvWidth/2,statY + 10)
	    dialogBg:addChild(leftMask,3)
	    leftMask:setTouchPriority(-(layerNum-1)*20-5)
	    leftMask:setIsSallow(true)
	    leftMask:setOpacity(0)

	    local rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFun)
	    rightMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth)/2,iconSize+20))
	    rightMask:setAnchorPoint(ccp(0,0))
	    rightMask:setPosition(dialogBg:getContentSize().width/2 + tvWidth/2,statY+10)
	    dialogBg:addChild(rightMask,4)
	    rightMask:setTouchPriority(-(layerNum-1)*20-5)
	    rightMask:setIsSallow(true)
	    rightMask:setOpacity(0)


	    statY = statY + iconSize + 50
    end
    
    if isNewVersion~=true then
	    
	end
	local rewardLb=GetTTFLabelWrap(rewardStr,25,CCSizeMake(dialogBgWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	rewardLb:setAnchorPoint(ccp(0,0))
	rewardLb:setPosition(ccp(30,statY))
	dialogBg:addChild(rewardLb,2)
	-- rewardLb:setColor(G_ColorYellowPro)
	statY = statY + rewardLb:getContentSize().height + 20


	if isNewVersion ~= true then
		local function helpHandler()
	        PlayEffect(audioCfg.mouseClick)
	        require "luascript/script/game/scene/gamedialog/versionMigrateDialog"
	        local td=versionMigrateDialog:new()
	        local tbArr={}
	        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("banben_helpBtnTxt"),false,layerNum+1)
	        sceneGame:addChild(dialog,layerNum + 1)
	    end
	    --local helpItem=GetButtonItem("banben_btnBig.png","banben_btnBigDown.png","banben_btnBigDown.png",helpHandler,2,getlocal("banben_helpBtnTxt"),25)
        local helpItem=GetButtonItem("banben_btn.png","banben_btnDown.png","banben_btn.png",helpHandler,2,getlocal("banben_helpBtnTxt"),25)
	    local helpMenu=CCMenu:createWithItem(helpItem)
	    helpMenu:setPosition(ccp(dialogBgCenterX,statY+helpItem:getContentSize().height/2))
	    helpMenu:setTouchPriority(-(layerNum-1)*20-3);
	    dialogBg:addChild(helpMenu)

	    statY = statY + helpItem:getContentSize().height + 20
	end

    
    local function shapeDiaTouch()
    
    end
    local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("banben_txtBg.png",CCRect(24, 24, 2, 2),shapeDiaTouch);
	spriteShapeDialog:setAnchorPoint(ccp(0.5,1))
    spriteShapeDialog:setContentSize(CCSizeMake(560,dialogBg:getContentSize().height-90 - statY))
	spriteShapeDialog:setPosition(dialogBgCenterX,dialogBg:getContentSize().height-90)
	dialogBg:addChild(spriteShapeDialog,2)

	local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(dialogBgWidth/lineTop:getContentSize().width)
    lineTop:setPosition(dialogBgCenterX, statY)
    dialogBg:addChild(lineTop)

	
    
	local desTv, desLabel = G_LabelTableView(CCSizeMake(spriteShapeDialog:getContentSize().width-60,spriteShapeDialog:getContentSize().height - 20),descStr,25,kCCTextAlignmentLeft)
    desTv:setPosition(ccp(30,10))
    spriteShapeDialog:addChild(desTv,1)
    desTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(50)

	local titleStr
	if isNewVersion == true then
		titleStr = getlocal("banben_titleNew")
	else
		titleStr = getlocal("banben_titleOld")
	end
    local titleLb=GetTTFLabel(titleStr,32)
	titleLb:setPosition(ccp(dialogBgCenterX,dialogBg:getContentSize().height - 45))
	dialogBg:addChild(titleLb)

    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()
end


-- 实名认证领奖提示面板
function popDialog:initRealName(parent,layerNum,register,gotoRegister)
    local function closePanel(...)
        self:close()
    end
    local function nilFun()
    end
    local dialogBgWidth = 620
    local dialogBgCenterX = 310

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFun)
    dialogBg:setContentSize(CCSizeMake(dialogBgWidth,700))
    self.container=dialogBg

    
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFun)
    self.touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect1)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.touchDialogBg,layerNum)
    
    -- local spriteShapeDialog =LuaCCScale9Sprite:createWithSpriteFrameName("banben_txtBg.png",CCRect(24, 24, 2, 2),nilFun)
	local spriteShapeDialog = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),nilFun)
	spriteShapeDialog:setAnchorPoint(ccp(0.5,0))
	spriteShapeDialog:setPosition(dialogBgCenterX,20)
	dialogBg:addChild(spriteShapeDialog,1)
	spriteShapeDialog:setOpacity(120)
    
    local reward = {}
    if playerCfg.rnRegister then
        if playerCfg.rnRegister.backReward and playerCfg.rnRegister.backReward.reward then
            reward = playerCfg.rnRegister.backReward.reward
        end
    end
    local award=FormatItem(reward,nil,true) or {}

    
    local statY = 70
    local bottomMenu = CCMenu:create()
    local function rewardHandler()
    	if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
        PlayEffect(audioCfg.mouseClick)
        local function afterGetReward(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                base.getRNRegisterReward2 = 1
                if sData and sData.data and sData.data.reward then
	                local getReward = FormatItem(sData.data.reward)
	                for k,v in pairs(getReward) do
						G_addPlayerAward(v.type,v.key,v.id,v.num)
					end
	                G_showRewardTip(getReward)
	            end
                -- if mainUI.btnBar3 and mainUI.btnBar3.resetBtn then
                --     mainUI.btnBar3:resetBtn()
                -- end
	        elseif sData.ret == -1976 then
	        	base.getRNRegisterReward2 = 1
	        	-- if mainUI.btnBar3 and mainUI.btnBar3.resetBtn then
          --           mainUI.btnBar3:resetBtn()
          --       end
            end
        end
        if gotoRegister and register ~= true then
            G_setRealName()
        else
            socketHelper:getRealNameRegister(afterGetReward)
        end
        closePanel()      
    end
    local btnStr=getlocal("daily_scene_get")
    if gotoRegister and register ~= true then
        btnStr=getlocal("setRealName_gotoRegister")
    end
    local rewardItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",rewardHandler,2,btnStr,25)
    bottomMenu:addChild(rewardItem)
    bottomMenu:alignItemsHorizontallyWithPadding(30)
    bottomMenu:setPosition(ccp(dialogBgCenterX,statY))
    bottomMenu:setTouchPriority(-(layerNum-1)*20-3)
    dialogBg:addChild(bottomMenu,2)
    if register ~= true and gotoRegister==nil then
    	rewardItem:setEnabled(false)
    end

    statY = statY + 50
    

    if award ~= nil then
        local len = SizeOfTable(award)
        local iconSize = 90
        local rewardTv
        local tvWidth = 120 * len
        local moveF = false
        if tvWidth > dialogBg:getContentSize().width - 60 then
            tvWidth = dialogBg:getContentSize().width - 60
            moveF = true
        end
	    local function eventHandler(handler,fn,idx,cel)
		    if fn=="numberOfCellsInTableView" then     
		        return len
		    elseif fn=="tableCellSizeForIndex" then
		        return  CCSizeMake(120,iconSize)
		    elseif fn=="tableCellAtIndex" then
		        local cell=CCTableViewCell:new()
		        cell:autorelease()
		        local function isShowInfo()

		        end
				local icon = G_getItemIcon(award[idx+1],iconSize,true,layerNum,rewardTv,nil,nil,nil,nil,true)
		        icon:ignoreAnchorPointForPosition(false)
		        icon:setAnchorPoint(ccp(0.5,0.5))
		        icon:setPosition(ccp(60,iconSize/2))
		        icon:setIsSallow(false)
		        icon:setTouchPriority(-(layerNum-1)*20-2)
		        cell:addChild(icon)
		        icon:setTag(idx+1)
		        return cell
		    elseif fn=="ccTouchBegan" then
		        isTvMoved=false
		        return true
		    elseif fn=="ccTouchMoved" then
		        isTvMoved=true
		    elseif fn=="ccTouchEnded"  then
		       
		    end
		end
	    local function callback( ... )
	        return eventHandler(...)
	    end
	    local hd=LuaEventHandler:createHandler(callback)
	    rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(tvWidth,iconSize),nil)
	    rewardTv:setPosition(ccp((dialogBg:getContentSize().width - tvWidth)/2,statY))
	    if moveF == true then
		    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
		end
	    dialogBg:addChild(rewardTv,3)
	    rewardTv:setMaxDisToBottomOrTop(120)

	    local leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFun)
	    leftMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth)/2,iconSize+20))
	    leftMask:setAnchorPoint(ccp(1,0))
	    leftMask:setPosition(dialogBg:getContentSize().width/2 - tvWidth/2,statY - 10)
	    dialogBg:addChild(leftMask,3)
	    leftMask:setTouchPriority(-(layerNum-1)*20-5)
	    leftMask:setIsSallow(true)
	    leftMask:setOpacity(0)

	    local rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),nilFun)
	    rightMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth)/2,iconSize+20))
	    rightMask:setAnchorPoint(ccp(0,0))
	    rightMask:setPosition(dialogBg:getContentSize().width/2 + tvWidth/2,statY - 10)
	    dialogBg:addChild(rightMask,4)
	    rightMask:setTouchPriority(-(layerNum-1)*20-5)
	    rightMask:setIsSallow(true)
	    rightMask:setOpacity(0)


	    statY = statY + iconSize + 20
    end
    
	local rewardLb=GetTTFLabelWrap(getlocal("setRealName_getReward"),25,CCSizeMake(dialogBgWidth - 60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	rewardLb:setAnchorPoint(ccp(0.5,0))
	rewardLb:setPosition(ccp(dialogBgCenterX,statY))
	dialogBg:addChild(rewardLb,4)
	statY = statY + rewardLb:getContentSize().height + 20

	spriteShapeDialog:setContentSize(CCSizeMake(dialogBgWidth-40,statY - 20))

	statY = statY + 20


	local function helpHandler()
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/realNameRewardDialog"
        local td=realNameRewardDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("setRealName_help"),false,layerNum+1)
        sceneGame:addChild(dialog,layerNum + 1)
    end
    local helpItem=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",helpHandler,2,getlocal("setRealName_help"),25)
    local helpMenu=CCMenu:createWithItem(helpItem)
    helpMenu:setPosition(ccp(dialogBgCenterX,statY+helpItem:getContentSize().height/2))
    helpMenu:setTouchPriority(-(layerNum-1)*20-3);
    dialogBg:addChild(helpMenu,5)

    statY = statY + helpItem:getContentSize().height + 10

	local descTvH = dialogBg:getContentSize().height-170 - statY
	local desTv, desLabel = G_LabelTableView(CCSizeMake(dialogBgWidth-60,descTvH),getlocal("setRealName_msg"),25,kCCTextAlignmentLeft)
    desTv:setPosition(ccp(30,statY))
    dialogBg:addChild(desTv,6)
    desTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(50)
    desLabel:setColor(G_ColorGreen)


    -- local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    -- lineTop:setScaleX(dialogBgWidth/lineTop:getContentSize().width)
    -- lineTop:setPosition(dialogBgCenterX, dialogBg:getContentSize().height-150)
    -- dialogBg:addChild(lineTop)

    -- -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local stateSp = CCSprite:createWithSpriteFrameName("newRankSelfItemBg.png")
    -- -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    stateSp:setAnchorPoint(ccp(0.5,0.5))
    stateSp:setPosition(ccp(dialogBgCenterX,dialogBg:getContentSize().height-130))
    dialogBg:addChild(stateSp,6)


    local stateLb = GetTTFLabel(getlocal("setRealName_state"),28)
    stateLb:setAnchorPoint(ccp(1,0.5))
    stateLb:setPosition(ccp(dialogBgCenterX-5,dialogBg:getContentSize().height-130))
    dialogBg:addChild(stateLb,7)

    local stateLb2
    if register == true then
	    stateLb2 = GetTTFLabel(getlocal("setRealName_state_ok"),28)
	    stateLb2:setColor(G_ColorGreenLine)
	else
		stateLb2 = GetTTFLabel(getlocal("setRealName_state_no"),28)
		stateLb2:setColor(G_ColorRed)
	end
    stateLb2:setAnchorPoint(ccp(0,0.5))
    stateLb2:setPosition(ccp(dialogBgCenterX+5,dialogBg:getContentSize().height-130))
    dialogBg:addChild(stateLb2,8)


    local titleLb=GetTTFLabel(getlocal("setRealName_title"),32)
	titleLb:setPosition(ccp(dialogBgCenterX,dialogBg:getContentSize().height - 45))
	dialogBg:addChild(titleLb,9)

    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",closePanel)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    closeBtn:setPosition(ccp(dialogBg:getContentSize().width-closeBtnItem:getContentSize().width,dialogBg:getContentSize().height-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn,10)

    self.container:setPosition(getCenterPoint(sceneGame))
    sceneGame:addChild(self.container,layerNum+1)
    self:show()
end

--显示面板,加效果
function popDialog:show()

    --if self.isUseAmi~=nil then
       local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
       local function callBack()
           base:cancleWait()
       end
       local callFunc=CCCallFunc:create(callBack)
       
       local scaleTo1=CCScaleTo:create(0.1, 1.1);
       local scaleTo2=CCScaleTo:create(0.07, 1);

       local acArr=CCArray:create()
       acArr:addObject(scaleTo1)
       acArr:addObject(scaleTo2)
       acArr:addObject(callFunc)
        
       local seq=CCSequence:create(acArr)
       self.container:runAction(seq)
   --end
   
   
end

function popDialog:close()
	self.updateOnline = nil
	self:setIsShow(false)
    if self.isUseAmi~=nil then
	    local function realClose()
		    self.touchDialogBg:removeFromParentAndCleanup(true)
	        return self:realClose()
	    end
	   local fc= CCCallFunc:create(realClose)
	    local scaleTo1=CCScaleTo:create(0.1, 1.1);
	   local scaleTo2=CCScaleTo:create(0.07, 0.8);

	   local acArr=CCArray:create()
	   acArr:addObject(scaleTo1)
	   acArr:addObject(scaleTo2)
	   acArr:addObject(fc)
	    
	   local seq=CCSequence:create(acArr)
	   self.container:runAction(seq)
   else
        self:realClose()

   end
   
   
end
function popDialog:realClose()
    base.allShowedSmallDialog=base.allShowedSmallDialog-1
    self.container:removeFromParentAndCleanup(true)
    self.container=nil

end
function popDialog:tick()
	if self and self.startTick == true then
	    self:updateOnlinePackage()
	end
end

function popDialog:dispose() --释放方法
	base:removeFromNeedRefresh(self)
	self.startTick = nil
	self = nil
end
