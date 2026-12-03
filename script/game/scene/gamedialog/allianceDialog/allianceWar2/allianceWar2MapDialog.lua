allianceWar2MapDialog={}

function allianceWar2MapDialog:new(parent,index)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil
	self.parent=parent
	self.areaIndex=index
	self.cityCfgList={}
	self.tagOffset=518
	self.isRunningAction=false
	return nc
end

function allianceWar2MapDialog:init(layerNum)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	G_addSp_noPlist(self.bgLayer, "public/allianceWarNew/allianceWarNew_mapBkg.jpg", ccp(-30,520), {anchorCcp=ccp(0,1), childNum=0})

	self.cityCfgList=allianceWar2VoApi:getCityCfgListByArea(self.areaIndex)
	local cityPosX = 0
	local cityPosY = 0
	local namePosY = 0
	local occupyPosY = 0
	local cityNum = base.allianceWar2Switch
	for k,v in pairs(self.cityCfgList) do
		if k>cityNum then
			do break end
		end
		-- 判断是两个海岛，还是4个海岛
		if cityNum==2 then
			cityPosX = v.pos1[1]
			cityPosY = v.pos1[2]
		else
			cityPosX = v.pos2[1]
			cityPosY = v.pos2[2]
		end
		local function onClickCityIcon(object,name,tag)
			self:onClickCity(tag)
		end
		local cityIcon
		
		if k==1 then
			if cityNum>2 then
				namePosY = 20
				occupyPosY = 20
			else
				namePosY = 43
				occupyPosY = 50
			end
		elseif k==2 then
			if cityNum>2 then
				namePosY = 3
				occupyPosY = 22
			else
				namePosY = 25
				occupyPosY = 45
			end
		elseif k==3 then
			namePosY = 5
			occupyPosY = 15
		elseif k==4 then
			namePosY = 20
			occupyPosY = 20
		end
		cityIcon=LuaCCSprite:createWithSpriteFrameName(v.icon,onClickCityIcon)
		cityIcon:setTouchPriority(-(self.layerNum-1)*20-2)
		cityIcon:setTag(self.tagOffset+k)
		cityIcon:setPosition(ccp(cityPosX,cityPosY))
		if cityNum>2 then
			cityIcon:setScale(1.05-(k/10))
		end
		self.bgLayer:addChild(cityIcon,3)

		local nameFontSize = 23
		if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
			nameFontSize = 20
		end
		-- 名字
		local lbBg=G_addSp(self.bgLayer, ccp(cityPosX,cityPosY-40-namePosY), "allianceWarNew_nameBg.png", {anchorCcp=ccp(0.5,0.5), childNum=4})
		local nameLb=G_addWrapLb(lbBg, G_getC(lbBg), getlocal(v.name), G_getLS(20,16), G_getW(lbBg)-10, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	    -- 占领文字
	    local lbBg=G_addSp(self.bgLayer, ccp(cityPosX,cityPosY+40+occupyPosY), "allianceWarNew_stateBg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, tag=300+k})
		local nameLb=G_addWrapLb(lbBg, ccp(30, G_getH(lbBg)*0.5), getlocal("allianceWar2_no_occupied"), G_getLS(20,16), G_getW(lbBg)-35, {anchorCcp=ccp(0, 0.5), tag=400+k})
	end
	self.lastSelectedCityID=self.cityCfgList[1].id
	-- 小光圈
	self.selectedBg=CCSprite:createWithSpriteFrameName("allianceWarNew_select.png")
	self.selectedBg:setVisible(false)
	self.bgLayer:addChild(self.selectedBg,1)
	-- 大光圈
	self.selectedBg1=CCSprite:createWithSpriteFrameName("allianceWarNew_select.png")
	self.selectedBg1:setVisible(false)
	self.selectedBg1:setScale(1.2)
	self.bgLayer:addChild(self.selectedBg1,1)
	local fadeOut=CCFadeOut:create(0.5)
	local fadeIn=CCFadeIn:create(0.5)
	local acArr=CCArray:create()
	acArr:addObject(fadeIn)
	acArr:addObject(fadeOut)
	local seq=CCSequence:create(acArr)
	self.selectedBg1:runAction(CCRepeatForever:create(seq))
	local scaleSmall=CCScaleTo:create(0.5,1)
	local scaleBig=CCScaleTo:create(0.5,1.2)
	local acArr=CCArray:create()
	acArr:addObject(scaleSmall)
	acArr:addObject(scaleBig)
	local seq=CCSequence:create(acArr)
	self.selectedBg:runAction(CCRepeatForever:create(seq))


	self:refreshOccupy()

	return self.bgLayer
end

function allianceWar2MapDialog:refreshOccupy()
	self.cityCfgList=allianceWar2VoApi:getCityCfgListByArea(self.areaIndex)
	if self and self.cityCfgList then
		for k,v in pairs(self.cityCfgList) do
			-- 判断开关 几个战场
			if k>base.allianceWar2Switch then
				do break end
			end
			if v and v.id and self.bgLayer:getChildByTag(300+k) then
				local nameBgSp=self.bgLayer:getChildByTag(300+k)
				nameBgSp=tolua.cast(nameBgSp,"CCSprite")
				if nameBgSp and nameBgSp:getChildByTag(400+k) then
					local occupyLb=nameBgSp:getChildByTag(400+k)
					occupyLb=tolua.cast(occupyLb,"CCLabelTTF")
					if occupyLb then
						local str=""
						local status=allianceWar2VoApi:getStatus(v.id)
						if status==30 then
							str=getlocal("serverWarLocal_status_4")
							local cityData=allianceWar2VoApi:getCityDataByID(v.id)
							if cityData and cityData.allianceID1==nil and cityData.allianceID2==nil then
								str=getlocal("allianceWar2_no_occupied")
							end
						else
							-- print("v.id",v.id)
							local hasOwn=false
							local isInOccupy=allianceWar2VoApi:getIsInOccupy(v.id)
							-- print("isInOccupy",isInOccupy)
							-- print("status",status)
							if isInOccupy==true and status==40 then
								local ownsData=allianceWar2VoApi:getOwnsData()
								if ownsData then
									for m,n in pairs(ownsData) do
										if n and n.areaid and n.areaid==v.id then
											str=n.oName
											hasOwn=true
										end
									end
								end
							end
							-- local cityData=allianceWar2VoApi:getCityDataByID(v.id)
							-- print("hasOwn",hasOwn)
							if hasOwn==false then
							-- if cityData and cityData.ownerName then
							-- 	str=cityData.ownerName
							-- else
								str=getlocal("allianceWar2_no_occupied")
							end
						end
						occupyLb:setString(str)
					end
				end
			end
		end
	end
end


function allianceWar2MapDialog:onClickCity(tag)
	local index=tag-self.tagOffset
	local cityID=self.cityCfgList[index].id
	self.parent:showCityInfo(cityID)
end

function allianceWar2MapDialog:switchCityDesc(cityID)
end

function allianceWar2MapDialog:hideCityDesc()
end

function allianceWar2MapDialog:showCityDesc(cityID)
end

--被选中的城市显示特效
function allianceWar2MapDialog:showSelectedEffect(cityID)
	local cityIcon
	local cityType
	if(self.cityCfgList[cityID] and self.cityCfgList[cityID].id==cityID)then
		cityIcon=self.bgLayer:getChildByTag(cityID+self.tagOffset)
		cityType=self.cityCfgList[cityID].type
	else
		for k,v in pairs(self.cityCfgList) do
			if(v.id==cityID)then
				cityIcon=self.bgLayer:getChildByTag(k+self.tagOffset)
				cityType=v.type
				break
			end
		end
	end
	local px,py=cityIcon:getPosition()
	if cityType==1 then
		py = py - 2
	elseif cityType==2 then
		py = py + 16
	elseif cityType==3 then
		px = px + 10
		py = py + 10
	elseif cityType==4 then
		px = px + 10
		py = py + 12
	end
	self.selectedBg:setPosition(ccp(px+3,py-20))
	self.selectedBg:setVisible(true)
	self.selectedBg1:setPosition(ccp(px+3,py-20))
	self.selectedBg1:setVisible(true)
	self.lastSelectedCityID=cityID
end