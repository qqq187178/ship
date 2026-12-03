armorMatrixVoApi=
{
	armorMatrixInfo=nil,
	shopBuyTimeTb = 0,
}

function armorMatrixVoApi:clear()
	self.armorMatrixInfo=nil
	self.shopBuyTimeTb = 0
end

function armorMatrixVoApi:getInitFlag()
	if self.armorMatrixInfo==nil then
		return false
	else
		return true
	end
end

function armorMatrixVoApi:isOpenArmorMatrix()
	if base.armor==1 then
		return true
	else
		return false
	end
end

function armorMatrixVoApi:getPermitLevel()
	local permitLevel = 0
	local armorCfg=armorMatrixVoApi:getArmorCfg()
	if armorCfg and armorCfg.openLvLimit then
		permitLevel = armorCfg.openLvLimit
	end
	return permitLevel
end

function armorMatrixVoApi:checkOpen()
	if self:isOpenArmorMatrix() and playerVoApi:getPlayerLevel()>=self:getPermitLevel() then
		return true
	else
		return false
	end
end

function armorMatrixVoApi:canOpenArmorMatrixDialog(isTips)
	if self:isOpenArmorMatrix()==false then
		if isTips==false then
		else
			local str=getlocal("system_not_open",{getlocal("sample_build_name_105")})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
		end
		do return false end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		if isTips==false then
		else
			local str=getlocal("armorMatrix_building_not_permit",{getlocal("sample_build_name_105"),self:getPermitLevel()})
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
		end
		do return false end
	end
	return true
end

--弹出装甲矩阵面板
function armorMatrixVoApi:showArmorMatrixDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixDialog"
	local td=armorMatrixDialog:new()
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_105"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出仓库面板
function armorMatrixVoApi:showBagDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixBagDialog"
	local td=armorMatrixBagDialog:new()
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("armorMatrix_bag_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出装配面板,tankPos:坦克位置，index:布阵位置
function armorMatrixVoApi:showSelectDialog(tankPos,index,layerNum)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixSelectDialog"
	local td=armorMatrixSelectDialog:new(tankPos,index)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("armorMatrix_fleet_equipped"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--弹出面板信息
function armorMatrixVoApi:showInfoSmallDialog(id,layerNum,isShowBtn,rewardMid,level)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixInfoSmallDialog"
	local smallDialog=armorMatrixInfoSmallDialog:new()
	smallDialog:init(id,layerNum,isShowBtn,rewardMid,level)
	return smallDialog
end

--弹出升级面板
-- id:唯一id
function armorMatrixVoApi:showUpgradeSmallDialog(id,tankPos,layerNum,isShowBtn)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixUpgradeSmallDialog"
	local smallDialog=armorMatrixUpgradeSmallDialog:new()
	smallDialog:init(id,tankPos,layerNum,isShowBtn)
	return smallDialog
end

--弹出招募面板
function armorMatrixVoApi:showRecruitDialog(layerNum,selectedIndex)
	local sAutoKey = armorMatrixVoApi:getServerAutoKey()
	local function openDialog()
		require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixRecruitDialog"
		local td=armorMatrixRecruitDialog:new(selectedIndex)
		local tbArr={}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("recruit"),true,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if sAutoKey == 0 then
		armorMatrixVoApi:armorGetData(openDialog)
	else
		openDialog()
	end
	
end

--弹出剧情战役面板
function armorMatrixVoApi:showElitePointDialog(layerNum)
	G_closeAllCommonDialog()
    storyScene:setShow(0,1)
end

-- 批量分解弹板
function armorMatrixVoApi:showBulkSaleDialog(layerNum,sellBack)
	require "luascript/script/game/scene/gamedialog/armorMatrix/armorBulkSaleDialog"
	local smallDialog=armorBulkSaleDialog:new()
	smallDialog:init(layerNum,sellBack)
	return smallDialog
end

-- 获得经验弹板
function armorMatrixVoApi:showGetExpDialog(layerNum,titleStr,infoTb,isuseami)
	require "luascript/script/game/scene/gamedialog/armorMatrix/armorGetExpSmallDialog"
	local smallDialog=armorGetExpSmallDialog:new()
	smallDialog:init(layerNum,titleStr,infoTb,isuseami)
	return smallDialog
end

-- 套装效果弹板
function armorMatrixVoApi:showSuitDialog(layerNum,tankPos)
	require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixSuitSmallDialog"
	local smallDialog=armorMatrixSuitSmallDialog:new()
	smallDialog:init(layerNum,tankPos)
	return smallDialog
end

function armorMatrixVoApi:showSellRewardDialog(layerNum,callback,titleStr,desStr,dataInfo)
	require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixSellRewardSmallDialog"
	local sd=armorMatrixSellRewardSmallDialog:new(callback,dataInfo)
	sd:init(layerNum,titleStr,desStr)
end

function armorMatrixVoApi:showDescSmallDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixDescSmallDialog"
	local sd=armorMatrixDescSmallDialog:new()
	sd:init(layerNum)
end

--mid:"m1" armorCfg.matrixList配置的key
function armorMatrixVoApi:getCfgByMid(mid)
	local armorCfg=armorMatrixVoApi:getArmorCfg()
	if armorCfg and armorCfg.matrixList and armorCfg.matrixList[mid] then
		return armorCfg.matrixList[mid]
	else
		return nil
	end
end

function armorMatrixVoApi:getColorByQuality(quality)
	local color=G_attributeColor
	if quality then
	    if tonumber(quality)==1 then
	        color=G_attributeColor
	    elseif tonumber(quality)==2 then
	        color=G_PropertyColor18
	    elseif tonumber(quality)==3 then
	        color=G_PropertyColor19
	    elseif tonumber(quality)==4 then
	        color=G_PropertyColor20
	    elseif tonumber(quality)==5 then
	        color=G_PropertyColor21
		elseif tonumber(quality)==6 then
	        color=G_ColorRed
	    end
	end
    return color
end

function armorMatrixVoApi:getAttrByType(attType)
	local attrStr,pic="",""
	if attType==1 then
		pic="pro_ship_attack.png"
		attrStr=getlocal("tankAtk")
	elseif attType==2 then
		pic="pro_ship_life.png"
		attrStr=getlocal("tankBlood")
	elseif attType==3 then
		pic="skill_01.png"
		attrStr=getlocal("sample_skill_name_101")
	elseif attType==4 then
		pic="skill_02.png"
		attrStr=getlocal("sample_skill_name_102")
	elseif attType==5 then
		pic="skill_03.png"
		attrStr=getlocal("sample_skill_name_103")
	elseif attType==6 then
		pic="skill_04.png"
		attrStr=getlocal("sample_skill_name_104")
	end
    return attrStr,pic
end

function armorMatrixVoApi:getAttrAndValue(mid,level)
	local attrStr,value,vType="",0,0
	local cfg=self:getCfgByMid(mid)
	if cfg and cfg.attType and cfg.attType[1] then
		attrStr=self:getAttrByType(cfg.attType[1])
		value=cfg.att[1]+(level-1)*cfg.lvGrow[1]
		vType=cfg.attType[1]
	end
    return attrStr,value,vType
end

function armorMatrixVoApi:getEquipedData(tankPos,index)
	local mid,id,lv
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.used then
		if tankPos and index then
			if amInfo.used[tankPos] and amInfo.used[tankPos][index] then
				id=amInfo.used[tankPos][index]
				if id and id~=0 then
					mid,lv=self:getMidAndLevelById(id)
					return mid,id,lv
				end
			end
		end
	end
	return mid,id,lv
end

function armorMatrixVoApi:getEquipedPos(id)
	local tankPos,index
	local amInfo=self:getArmorMatrixInfo()
	if id and amInfo and amInfo.used then
		for k,v in pairs(amInfo.used) do
			if v then
				for kk,vv in pairs(v) do
					if vv and vv==id then
						tankPos,index=k,kk
						return tankPos,index
					end
				end
			end
		end
	end
	return tankPos,index
end

function armorMatrixVoApi:getEquipedAttr(tankPos)
	local tb={0,0,0,0,0,0}
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.used and tankPos and amInfo.used[tankPos] then
		for k,v in pairs(amInfo.used[tankPos]) do
			local id=v
			-- print("id~~~~~~",id)
			if id and id~=0 then
				local mid,lv=self:getMidAndLevelById(id)
				-- print("mid,lv~~~~~~",mid,lv)
				local attrStr,value,vType=self:getAttrAndValue(mid,lv)
				if tb[vType]==nil then
					tb[vType]=value
				else
					tb[vType]=tb[vType]+value
				end
			end
		end
	end
	local allAddValue=0
	local tab=armorMatrixVoApi:getMatrixSuit(tankPos)
	for k,v in pairs(tab) do
		if v and v.value and v.value>0 then
			allAddValue=allAddValue+v.value
		end
	end
	for k,v in pairs(tb) do
		if tb[k] then
			tb[k]=tb[k]+(allAddValue*100)
		end
	end
	return tb
end

--获取图标
--param part: 支援部队的位置; iconWidth: 图标里面的配件的尺寸(无效); bgWidth: 整个图标的尺寸; callback: 点击事件; isAddLv 是否添加等级，默认添加
function armorMatrixVoApi:getArmorMatrixIcon(mid,iconWidth,bgWidth,callback,lv)
	local cfg=self:getCfgByMid(mid)
	local iconSP="armorMatrix_"..cfg.part..".png"
	local iconBg
	local quality=cfg.quality
	-- print("cfg.part,quality",cfg.part,quality)
	-- local spColor=ccc3(130, 169, 255)
	if(quality==1)then
		iconBg="iconBg_gray.png"
	elseif(quality==2)then
		iconBg="iconBg_green.png"
	elseif(quality==3)then
		iconBg="iconBg_blue.png"
	elseif(quality==4)then
		iconBg="iconBg_purple.png"
	elseif(quality==5)then
		iconBg="iconBg_orange.png"
	elseif(quality==6)then
		iconBg="iconBg_red.png"
	end
	local icon,cIcon=GetBgIcon(iconSP,callback,iconBg,iconWidth,bgWidth)
	if icon then
		local scale=icon:getScale()
		local sp=icon:getChildByTag(99)
		if sp then
			--iconWidth无效，icon和sp固定比例1:1
			sp:setScale(bgWidth*(1/scale)/sp:getContentSize().width)
			-- if spColor then
			-- 	sp:setColor(spColor)
			-- end
		end
		if cIcon then
			cIcon:setTag(111)
		end
	end
	if lv then
		local lvBg=CCSprite:createWithSpriteFrameName("amHeaderBg.png")
		lvBg:setAnchorPoint(ccp(1,0))
		lvBg:setPosition(ccp(icon:getContentSize().width-6,7))
		lvBg:setFlipX(true)
		icon:addChild(lvBg)
		lvBg:setTag(2002)
		local lvLb=GetTTFLabel(getlocal("fightLevel",{lv}),G_t11)
		lvLb:setAnchorPoint(ccp(1,0))
		lvLb:setPosition(ccp(icon:getContentSize().width-12,7))
		icon:addChild(lvLb,1)
		lvLb:setTag(2001)
		local color=self:getColorByQuality(quality)
		lvLb:setColor(color)
		lvBg:setScaleX((lvLb:getContentSize().width+25)/lvBg:getContentSize().width)
		lvBg:setScaleY(lvLb:getContentSize().height/lvBg:getContentSize().height)
	end
	-- if id then
	-- 	local idLb=GetTTFLabel(id,25)
	-- 	idLb:setPosition(getCenterPoint(icon))
	-- 	icon:addChild(idLb,1)
	-- end
	return icon
end

function armorMatrixVoApi:initData(data)
	if data then
		if not self.armorMatrixInfo then
			require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
			self.armorMatrixInfo=armorMatrixInfoVo:new()
		end
		self.armorMatrixInfo:initWithData(data)
		if data.shopAt then
			self.shopBuyTimeTb = data.shopAt
		end
	end
end

-- get 接口
function armorMatrixVoApi:armorGetData(refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:initData(sData.data.armor)
			self.serverAutoKey = sData.data.armor.auto
			if refreshCalback then
				refreshCalback()
			end
		end
	end
	socketHelper:armorGet(callback)
end

function armorMatrixVoApi:getServerAutoKey()
	if self.serverAutoKey then
		return self.serverAutoKey
	end
	return 0
end

-- 招募接口
function armorMatrixVoApi:armorRecruitData(free,num,type,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)
			end

			-- if sData and sData.data and sData.data.amreward then
			-- 	for k,v in pairs(sData.data.amreward) do
			-- 		self:addArmorInfoById(k,v)
			-- 	end
			-- end
			local rewardP={}
			if sData and sData.data and sData.data.report then
				self.isAdd = sData.data.add
				for k,v in pairs(sData.data.report) do
					local rewardItem=FormatItem(v)
					if rewardItem[1].key ~= "exp" then
						G_addPlayerAward(rewardItem[1].type,rewardItem[1].key,rewardItem[1].id,rewardItem[1].num)
					end
					table.insert(rewardP,rewardItem[1])

					-- if rewardItem[1].type=="am" and rewardItem[1].key~="exp" then
					-- 	local cfg=self:getCfgByMid(rewardItem[1].key)
					-- 	if cfg.quality>=4 then
					-- 		local paramTab={}
					-- 		paramTab.functionStr="armor"
					-- 		paramTab.addStr="i_also_want"
					-- 		local message={key="armorMatrix_chatMessage1",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("armorMatrix_color_" .. cfg.quality),rewardItem[1].name}}
					-- 		chatVoApi:sendSystemMessage(message,paramTab)
					-- 	end
					-- end
					
				end
			end

			
            --大陆审核添加奖励
            if sData and sData.data and sData.data.hReward then
				local haward = sData.data.hReward
				if base.harmonyversion == 1 and haward and haward[1] then
					local hawardf = FormatItem(haward[1])
					local hitem = hawardf[1]
					G_addPlayerAward(hitem.type,hitem.key,hitem.id,hitem.num)
		        end
		    end
			eventDispatcher:dispatchEvent("armorMatrix.dialog.refresh",{})
			local expitem = {}
			local cbRewardTb = {}
			local expCount = 0
			for k, v in pairs(rewardP) do
				if v.key ~= "exp" then
					table.insert(cbRewardTb,v)
				else
					expCount = expCount + v.num
					expitem = v
				end
			end
			if expCount ~= 0 then
				expitem.num = expCount
				table.insert(cbRewardTb,expitem)
			end
			if refreshCalback then
				refreshCalback(cbRewardTb,self.isAdd)
			end
			if base.playIntegrateSwitch == 1 then
				eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
			end
		end
	end
	socketHelper:armorRecruit(free,num,type,callback)
end

function armorMatrixVoApi:getAutoKey()
	local cacheKey="armorRecruit_auto_"..playerVoApi:getUid()
	return CCUserDefault:sharedUserDefault():getIntegerForKey(cacheKey)
end

function armorMatrixVoApi:setAutoKey(flag)
	local cacheKey="armorRecruit_auto_"..playerVoApi:getUid()
	CCUserDefault:sharedUserDefault():setIntegerForKey(cacheKey,flag)
	CCUserDefault:sharedUserDefault():flush()
end

-- 扩容 接口
function armorMatrixVoApi:armorAddBag(refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)
			end
			if refreshCalback then
				refreshCalback()
			end
		end
	end
	socketHelper:armorAddbag(callback)
end

-- 使用和卸下
function armorMatrixVoApi:armorUsedAndRemove(line,id,pos,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)

				G_sendGerEvent("e2001")
			end
			eventDispatcher:dispatchEvent("armorMatrix.dialog.refresh",{})
			if refreshCalback then
				refreshCalback()
			end
			if(sData and sData.data and sData.data.oldfc and sData.data.newfc)then
				playerVoApi:setPlayerPower(tonumber(sData.data.newfc))
                --G_showNumberChange(sData.data.oldfc,sData.data.newfc,true)
            end

            if chapterTaskVoApi then
		        chapterTaskVoApi:addTaskProgressByType("jq29")
		    end
		end
	end
    socketHelper:armorUsed(line,id,pos,callback)
end

-- 一键装配和部队位置互换
function armorMatrixVoApi:armorAssembly(line,line2,armors,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)

				G_sendGerEvent("e2001")
				if chapterTaskVoApi then
			        chapterTaskVoApi:addTaskProgressByType("jq29")
			    end
			end
			if refreshCalback then
				refreshCalback(sData.data)
			end
			if(sData and sData.data and sData.data.oldfc and sData.data.newfc)then
				playerVoApi:setPlayerPower(tonumber(sData.data.newfc))
                --G_showNumberChange(sData.data.oldfc,sData.data.newfc,true)
            end
		end
	end
    socketHelper:armorAssembly(line,line2,armors,callback)
end

-- 升级接口
function armorMatrixVoApi:armorUpgrade(id,level,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				local armor=sData.data.armor
				if armor.info then
					for k,v in pairs(armor.info) do
						self:addArmorInfoById(k,v)
					end
				end
				if armor.exp then
					self.armorMatrixInfo.exp=armor.exp
				end
			end
			eventDispatcher:dispatchEvent("armorMatrix.dialog.refresh",{})
			if refreshCalback then
				refreshCalback()
			end
		end
	end
	local _,nowLevel=armorMatrixVoApi:getMidAndLevelById(id)
	if nowLevel==playerVoApi:getPlayerLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_upgrade_limit"),30)
		return
	end
	socketHelper:armorUpgrade(id,level,callback)
end

-- 分解接口
function armorMatrixVoApi:armorResolve(id,quality,refreshCalback)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)
			end
			eventDispatcher:dispatchEvent("armorMatrix.dialog.refresh",{})
			if refreshCalback then
				refreshCalback()
			end
		end
	end
	socketHelper:armorResolve(id,quality,callback)
end

function armorMatrixVoApi:getArmorMatrixInfo()
	return self.armorMatrixInfo
end

function armorMatrixVoApi:setArmorMatrixInfo(armor)
	if not self.armorMatrixInfo then
		require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
		self.armorMatrixInfo=armorMatrixInfoVo:new()
	end
	self.armorMatrixInfo:initWithData(armor)
end

function armorMatrixVoApi:getAllArmorMatrix()
	if self.armorMatrixInfo and self.armorMatrixInfo.info then
		return self.armorMatrixInfo.info
	else
		return nil
	end
end

function armorMatrixVoApi:getArmorCfg()
	return armorCfg
end

-- type 1:普通(只有单抽) 2：高级
-- num 1:免费或抽一次 10：抽10次
function armorMatrixVoApi:getRecruitCost(type,num)
	local armorCfg=self:getArmorCfg()
	local cost=0
	local freeFlag=false
	local freeNum=0
	local lastTime=0
	if self.armorMatrixInfo then
		if type==1 then
			local freeTb=self.armorMatrixInfo.free[1]
			if freeTb then
				if freeTb[2]>0 then
					cost=0
					freeFlag=true
				else
					lastTime=freeTb[1]
					if base.serverTime-lastTime>=armorCfg.needFreeTime1 then
						cost=0
						freeFlag=true
					else
						cost=armorCfg.moneyCost1
					end
					lastTime=armorCfg.needFreeTime1+lastTime
				end
				freeNum=freeTb[2]+math.floor((base.serverTime-freeTb[1])/armorCfg.needFreeTime1)
				if freeNum>armorCfg.maxFreeNum1 then
					freeNum=armorCfg.maxFreeNum1
				end
			end
		else
			if num==10 then
				cost=armorCfg.moneyCost2*num*armorCfg.discount
			else
				local freeTb=self.armorMatrixInfo.free[2]
				if freeTb then
					lastTime=freeTb[1]
					if freeTb[2]>0 then
						cost=0
						freeFlag=true
					else
						if base.serverTime-lastTime>=armorCfg.needFreeTime2 then
							cost=0
							freeFlag=true
						else
							cost=armorCfg.moneyCost2
						end
						lastTime=armorCfg.needFreeTime2+lastTime
					end
					
					freeNum=freeTb[2]+math.floor((base.serverTime-freeTb[1])/armorCfg.needFreeTime2)
					if freeNum>armorCfg.maxFreeNum2 then
						freeNum=armorCfg.maxFreeNum2
					end
				end
			end
		end
	end
	return cost,freeFlag,freeNum,lastTime
end

-- num:数量 （传0 判断是否满了）
-- return nil:数据未初始化
function armorMatrixVoApi:bagIsOver(num)
	if not self.armorMatrixInfo then
		return nil
	end

	if not num then
		num=0
	end

	local info=self.armorMatrixInfo.info or {} -- 所有装甲
	local haveNum=SizeOfTable(info)
	local usedNum=armorMatrixVoApi:getEquipedNum()

	local flag=true
	local leftNum=self.armorMatrixInfo.count-(haveNum-usedNum)
	if leftNum>=num then
		flag=false
	end

	return flag,leftNum
end

-- 仓库的list
-- filterMid:筛选id，只需要此mid的方阵
function armorMatrixVoApi:getBagList(isSort,filterMid)
	local bagList={}
	local info=self.armorMatrixInfo.info or {} -- 所有装甲
	local used=self.armorMatrixInfo.used or {}
	local tmpUsed={}

	for k,v in pairs(used) do
		for kk,vv in pairs(v) do
			tmpUsed[vv]=1
		end
	end
	for k,v in pairs(info) do
		if not tmpUsed[k] then
			if filterMid==nil then
				table.insert(bagList,k)
			else
				if filterMid==v[1] then
					table.insert(bagList,k)
				end
			end
		end
	end

	local armorCfg=self:getArmorCfg()
	local function sortFunc(a,b)
		local mid1=info[a][1]
		local mid2=info[b][1]
		local cfg1=self:getCfgByMid(mid1)
		local cfg2=self:getCfgByMid(mid2)
		local quality1=cfg1.quality
		local quality2=cfg2.quality
		if quality1==quality2 then
			local part1=cfg1.part
			local part2=cfg2.part
			if part1==part2 then
				return info[a][2]>info[b][2] -- 最后level
			else -- 次 部位
				return part1<part2
			end
		else -- 先品质
			return quality1>quality2
		end
	end
	if isSort~=false then
		table.sort(bagList,sortFunc)
	end
	return bagList
end

-- 获取仓库内未强化的某种方阵总数量
function armorMatrixVoApi:getNoUpgradeArmorFromBag(filterMid)
	local bagList={}
	local info=self.armorMatrixInfo.info or {} -- 所有装甲
	local used=self.armorMatrixInfo.used or {}
	local tmpUsed={}
	for k,v in pairs(used) do
		for kk,vv in pairs(v) do
			tmpUsed[vv]=1
		end
	end
	for k,v in pairs(info) do
		if not tmpUsed[k] then
			if filterMid==nil then
				table.insert(bagList,k)
			else
				if filterMid==v[1] and v[2] == 1 then
					table.insert(bagList,k)
				end
			end
		end
	end
	return bagList
end

-- 根据id活动 mid 和 level
function armorMatrixVoApi:getMidAndLevelById(id)
	if id and self.armorMatrixInfo and self.armorMatrixInfo.info[id] then
		return self.armorMatrixInfo.info[id][1],self.armorMatrixInfo.info[id][2]
	end
	return nil
end

-- 获取本次扩容消耗金币
-- return nil:仓库已扩容到最大 cost:金币数量
function armorMatrixVoApi:getAddBagCost()
    local nowStoreCount=self.armorMatrixInfo.count or 50

    local armorCfg=self:getArmorCfg()

    local storeHouseMaxNum=armorCfg.storeHouseMaxNum
    if nowStoreCount>=storeHouseMaxNum then -- 已扩容到最大
    	return nil
    end

    local cost=0
    
    local addStoreHouseCost=armorCfg.addStoreHouseCost
    local startStoreCount=armorCfg.storeHouseNum
    local addStoreHouseNum=armorCfg.addStoreHouseNum
    local buyStoreNum=(nowStoreCount-startStoreCount)/addStoreHouseNum+1
    return addStoreHouseCost[buyStoreNum] or addStoreHouseCost[SizeOfTable(addStoreHouseCost)]
end

-- 能升的最大等级
-- return nil:已经升到最大等级 upgradeLevel:0 经验不足不能升级 n:最大能升n级  oneExp:升一级所需经验 totalExp：升 upgradeLevel 级所需经验
function armorMatrixVoApi:canUpgradeMaxlevel(id)
	local armorCfg=armorMatrixVoApi:getArmorCfg()
	local mid,level=self:getMidAndLevelById(id)

	local armorCfg=armorMatrixVoApi:getArmorCfg()
	local cfg=self:getCfgByMid(mid)
	local quality=cfg.quality --  品质

	local levelLimit=armorCfg.upgradeMaxLv[quality]
	if level>=levelLimit then
		return nil -- 已经升到最大等级
	end

	-- 能升的最大等级不能超过玩家等级
	local playerLevel=playerVoApi:getPlayerLevel()
	if levelLimit>playerLevel then
		levelLimit=playerLevel
	end

	
	local part=cfg.part -- 支援部队部位


	local consumeTb=armorCfg["upgradeResource" .. quality][part]
	local haveExp=self.armorMatrixInfo.exp or 0
	
	local upgradeLevel=0
	for i=level+1,levelLimit do
		local needExp=consumeTb[i] or consumeTb[SizeOfTable(consumeTb)]
		if needExp>haveExp then
			break
		else
			upgradeLevel=upgradeLevel+1
			haveExp=haveExp-needExp
		end
	end

	local oneExp=consumeTb[level+1] or consumeTb[SizeOfTable(consumeTb)] -- 升一级所需经验
	local totalExp=(self.armorMatrixInfo.exp or 0)-haveExp -- 升 upgradeLevel 级所需jianyan

	if level==playerLevel and haveExp>=oneExp then
		return 1,oneExp,totalExp -- 按钮是亮的，能点击，提示装甲等级不能超过玩家等级
	end

	return upgradeLevel,oneExp,totalExp

end

function armorMatrixVoApi:getArmorExp()
	return self.armorMatrixInfo.exp
end

-- 奖励是前台格式，添加经验
function armorMatrixVoApi:addArmorExp(value)
	if not self.armorMatrixInfo then -- 没有调过get不需要添加
		return 
	end
	self.armorMatrixInfo.exp=(self.armorMatrixInfo.exp or 0)+value
end

function armorMatrixVoApi:setArmorExp(value)
	if not self.armorMatrixInfo then
		return 
	end
	self.armorMatrixInfo.exp=value
end

-- 获得新装甲前台自己添加
-- id=m198726 value={mid,level}
function armorMatrixVoApi:addArmorInfoById(id,value)
	if not self.armorMatrixInfo then -- 没有调过get不需要添加
		return 
	end
	if not self.armorMatrixInfo.info then
		self.armorMatrixInfo.info={}
	end
	self.armorMatrixInfo.info[id]=value
end

-- id=m198726
function armorMatrixVoApi:removeArmorInfoById(id)
	if not self.armorMatrixInfo then -- 没有调过get不需要删除（按说不应该存在这种情况）
		return 
	end
	if not self.armorMatrixInfo.info then
		return
	end
	self.armorMatrixInfo.info[id]=nil
end

--一只部队最好装甲矩阵(按战斗力排序)
--tankPos:第几只部队
function armorMatrixVoApi:getBestArmor(tankPos)
	-- 按位置排序(不包含套装)
	local armor={0,0,0,0,0,0}
	local isEmpty=true
	local isSame=true
	local tmpValueTb={{},{},{},{},{},{}}
	local bagList=self:getBagList(false)
	local function compareById(id)
		if id then
			local mid,lv=self:getMidAndLevelById(id)
			if mid and lv then
				local cfg=self:getCfgByMid(mid)
				if cfg and cfg.part and cfg.attType then
					local tmpTb=tmpValueTb[cfg.part]
					for k,v in pairs(cfg.attType) do
						if cfg.att and cfg.att[k] and cfg.lvGrow and cfg.lvGrow[k] then
							local value=cfg.att[k]+cfg.lvGrow[k]*lv
							if tmpTb and tmpTb[2] then
								local tmpValue=tmpTb[2] or 0
								if tmpValue<value then
									tmpValueTb[cfg.part]={id,value}
								end
							else
								tmpValueTb[cfg.part]={id,value}
							end
						end
					end
				end
			end
		end
	end
	for k,v in pairs(bagList) do
		compareById(v)
	end
	local amInfo=self:getArmorMatrixInfo()
	local usedTb={}
	if amInfo and amInfo.used and amInfo.used[tankPos] then
		usedTb=amInfo.used[tankPos]
		for k,v in pairs(usedTb) do
			compareById(v)
		end
	end
	-- print("tmpValueTb~~~~~~~~",tmpValueTb)
	-- G_dayin(tmpValueTb)
	for k,v in pairs(tmpValueTb) do
		if v and v[1] then
			armor[k]=v[1]
			isEmpty=false
		end
	end
	--isSame
	for k,v in pairs(armor) do
		if v and usedTb then
			-- print("v,usedTb[k]",v,usedTb[k])
			if usedTb[k]==nil and (v and v~=0) then
				isSame=false
			elseif v==usedTb[k] then
				-- isSame=true
			elseif v==0 or usedTb[k]==0 then
				isSame=false
			else
				local mid1,lv1=self:getMidAndLevelById(v)
				local mid2,lv2=self:getMidAndLevelById(usedTb[k])
				-- print("mid1,mid2,lv1,lv2",mid1,mid2,lv1,lv2)
				if mid1==mid2 and lv1==lv2 then
					-- isSame=true
				else
					isSame=false
				end
			end
		end
	end
	if isEmpty==true then
		isSame=false
	end
	-- print("armor,isEmpty,isSame",armor,isEmpty,isSame)
	return armor,isEmpty,isSame
end

--根据部队属性获取部队名字
function armorMatrixVoApi:getNameByAttr(tankPos)
	local name,attKey,value="",0,0
	local tab=self:getEquipedAttr(tankPos)
	if tab then
		for k,v in pairs(tab) do
			if v and value<v then
				attKey=k
				value=v
			end
		end
	end
	if attKey>0 then
		name=self:getAttrByType(attKey)
	end
	return name
end

--可以装配的装甲矩阵
function armorMatrixVoApi:canEquipArmor(tankPos,index,perPageNum)
	local list={}
	local infoData=armorMatrixVoApi:getArmorMatrixInfo()
	local bagList=self:getBagList(false)
	if bagList then
		for k,v in pairs(bagList) do
			if v and infoData.info and infoData.info[v] then
				local id=v
				local mid=infoData.info[v][1]
				local lv=tonumber(infoData.info[v][2])
				local cfg=armorMatrixVoApi:getCfgByMid(mid)
				-- print("cfg.part,self.index",cfg.part,self.index)
				if cfg and cfg.part and cfg.part==index then
					local index1=tonumber(string.sub(mid,2))
					table.insert(list,{id=id,mid=mid,lv=lv,quality=cfg.quality,index=index1})
				end
			end
		end
		local function sortFunc(a,b)
			if a.quality==b.quality then
				if a.lv==b.lv then
					return a.index<b.index
				else
					return a.lv>b.lv
				end
			else
				return a.quality>b.quality
			end
		end
		table.sort(list,sortFunc)
	end
	local tmpList=list
	if perPageNum and perPageNum>0 then
		tmpList={}
		-- local listNum=SizeOfTable(list)
		-- local maxPage=math.ceil(listNum/perPageNum)
		for k,v in pairs(list) do
			local page=math.ceil(k/perPageNum)
			-- print("k,page,v.quality,v.lv,v.mid",k,page,v.quality,v.lv,v.mid)
			if tmpList[page]==nil then
				tmpList[page]={}
			end
			table.insert(tmpList[page],v)
		end
	end
	return tmpList
end

--套装效果 返回数量位置固定{2,4,2}，有4件，前面2项品阶相同；没有4件按品阶顺序
function armorMatrixVoApi:getMatrixSuit(tankPos,amTab)
	local armorCfg=armorMatrixVoApi:getArmorCfg()
	local amInfo=self:getArmorMatrixInfo()
	local tmpTb={}
	local tb={}
	if amTab then
		tb=amTab
	else
		if amInfo and amInfo.used and tankPos and amInfo.used[tankPos] then
			tb=amInfo.used[tankPos]
		end
	end
	for k,v in pairs(tb) do
		local id=v
		if id and id~=0 then
			local mid,lv=self:getMidAndLevelById(id)
			local cfg=self:getCfgByMid(mid)
			local quality=cfg.quality
			if tmpTb[quality] then
				tmpTb[quality]=tmpTb[quality]+1
			else
				tmpTb[quality]=1
			end
		end
	end
	local tab={}
	for i=1,3 do
		if tab[i]==nil then
			local item={quality=1,num=2,value=0}
			if i==2 then
				item.num = 4
			end
			tab[i]=item
		end
	end

	local sixFlag = false
	local maxQuality = #armorCfg.upgradeMaxLv
	-- 先找6
	for k=maxQuality,3,-1 do
		if tmpTb[k] and tmpTb[k]==6 then
			tab[1].quality=k
			tab[2].quality=k
			tab[3].quality=k
			sixFlag = true
			do break end
		end
	end

	if sixFlag==false then

		local sixFour = 0
		-- 找4
		for k=maxQuality,3,-1 do
			if tmpTb[k] and tmpTb[k]>=4 then
				tab[1].quality=k
				tab[2].quality=k
				sixFour = k
				do break end
			end
		end

		if sixFour>0 then -- 有4的
			-- 再找一个2
			for k=maxQuality,3,-1 do
				if k~=sixFour and tmpTb[k] and tmpTb[k]>=2 then
					tab[3].quality=k
					do break end
				end
			end
		else -- 没有4，则最多能找到3个2
			-- 找2
			local idx = 1
			for k=maxQuality,3,-1 do
				if tmpTb[k] and tmpTb[k]>=2 then
					tab[idx].quality=k
					tab[idx].num = 2
					idx = idx + 1
				end
			end
			-- 如果只有两个2，则中间不显示点亮
			if idx==3 then
				tab[3].quality = tab[2].quality
				tab[3].num = 2
				tab[2].quality = 1
				tab[2].num = 4
			end
		end
	end

	-- local minNum,midNum,maxNum=tab[1].num,tab[2].num,tab[1].num+tab[2].num
	-- if (tmpTb[3] and tmpTb[3]>=maxNum) or (tmpTb[4] and tmpTb[4]>=maxNum) then
	-- 	if tmpTb[3] and tmpTb[3]>=maxNum then
	-- 		tab[1].quality=3
	-- 		tab[2].quality=3
	-- 		tab[3].quality=3
	-- 	else
	-- 		tab[1].quality=4
	-- 		tab[2].quality=4
	-- 		tab[3].quality=4
	-- 	end
	-- elseif (tmpTb[3] and tmpTb[3]>=midNum) or (tmpTb[4] and tmpTb[4]>=midNum) then
	-- 	if tmpTb[3] and tmpTb[3]>=midNum then
	-- 		tab[1].quality=3
	-- 		tab[2].quality=3
	-- 		if tmpTb[4] and tmpTb[4]>=minNum then
	-- 			tab[3].quality=4
	-- 		end
	-- 	else
	-- 		tab[1].quality=4
	-- 		tab[2].quality=4
	-- 		if tmpTb[3] and tmpTb[3]>=minNum then
	-- 			tab[3].quality=3
	-- 		end
	-- 	end
	-- elseif (tmpTb[3] and tmpTb[3]>=minNum) or (tmpTb[4] and tmpTb[4]>=minNum) then
	-- 	if (tmpTb[3] and tmpTb[3]>=minNum) and (tmpTb[4] and tmpTb[4]>=minNum) then
	-- 		tab[1].quality=3
	-- 		tab[3].quality=4
	-- 	elseif tmpTb[3] and tmpTb[3]>=minNum then
	-- 		tab[1].quality=3
	-- 	else
	-- 		tab[1].quality=4
	-- 	end 
	-- end
	for k,v in pairs(tab) do
		if v and v.quality and v.num then
			if armorCfg.matrixSuit and armorCfg.matrixSuit[v.quality] and armorCfg.matrixSuit[v.quality][v.num] then
				tab[k].value=armorCfg.matrixSuit[v.quality][v.num][1]
				tab[k].value2=armorCfg.matrixSuit[v.quality][v.num][2]
			end
		end
	end

	return tab
end

--套装图标
function armorMatrixVoApi:getSuitIcon(quality,num,size,callback,isNumGray)
	local iconBg
	if(quality==0 or quality==1)then
		iconBg="amIconBgGray.png"
	elseif(quality==2)then
		iconBg="amIconBgGreen.png"
	elseif(quality==3)then
		iconBg="amIconBgBlue.png"
	elseif(quality==4)then
		iconBg="amIconBgPurple.png"
	elseif(quality==5)then
		iconBg="amIconBgOrange.png"
	elseif(quality==6)then
		iconBg="iconBg_red.png"
	end
	local icon
	if iconBg then
		icon=LuaCCSprite:createWithSpriteFrameName(iconBg,callback)
		icon:setScale(size/icon:getContentSize().width)
		local suitIcon
		if isNumGray==true then
			suitIcon=GraySprite:createWithSpriteFrameName("amBuffIcon3.png")
		else
			suitIcon=CCSprite:createWithSpriteFrameName("amBuffIcon"..quality..".png")
		end
		suitIcon:setPosition(getCenterPoint(icon))
		icon:addChild(suitIcon)
		if num and num>0 then
			if isNumGray==true or quality==3 or quality==4 or quality==5 or quality==6 then
				local numBg
				if isNumGray==true then
					numBg=GraySprite:createWithSpriteFrameName("amBuffNumBg.png")
				else
					numBg=CCSprite:createWithSpriteFrameName("amBuffNumBg.png")
				end
				if numBg then
					numBg:setPosition(ccp(icon:getContentSize().width-13,13))
					icon:addChild(numBg,1)
					numBg:setScale(1.9)
					local numLb=GetTTFLabel(num,19)
					numLb:setPosition(getCenterPoint(numBg))
					numBg:addChild(numLb,1)
				end
			end
		end
	end
	return icon
end

function armorMatrixVoApi:getEquipedNum()
	local num,maxNum=0,36
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.used then
		for k,v in pairs(amInfo.used) do
			if v then
				for kk,vv in pairs(v) do
					if vv and vv~=0 then
						num=num+1
					end
				end
			end
		end
	end
	return num,maxNum
end

--计算出了除了装备之外的数量
function armorMatrixVoApi:getEquipedNum2(key)
	local num=0
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.info then
		local keyTb={}
		for k,v in pairs(amInfo.used) do
			for k1,v1 in pairs(v) do
				keyTb[k1+(k-1)*6]=v1
			end
		end
		for k,v in pairs(amInfo.info) do
			local isUse=false
			for k1,v1 in pairs(keyTb) do
				if k==v1 then
					isUse=true
				end
			end
			if v[1]==key and isUse==false then
				num=num+1
			end
		end
	end
	return num
end

function armorMatrixVoApi:getDecomposeExp(mid,lv)
	local armorCfg=self:getArmorCfg()

	local cfg=self:getCfgByMid(mid)
	local deExp=cfg.decompose.exp
	--海兵方阵遣散部队获得经验提升x%（增加类）
	local buffNum=G_addBuff("b41") or 0
	deExp=math.ceil(deExp*(1+buffNum))

	local quality=cfg.quality --  品质
	local part=cfg.part -- 支援部队部位
	local consumeTb=armorCfg["upgradeResource" .. quality][part]
	if lv==0 then
		lv=1
	end
	local needExp=0
	for i=lv,1,-1 do
		needExp=needExp+consumeTb[i]
	end

	local tatalExp=deExp+math.floor(needExp*armorCfg.resolveupgradeResource)
	return tatalExp
end

function armorMatrixVoApi:getDescByMid(mid)
	local desc=""
	if mid then
		local cfg=self:getCfgByMid(mid)
		if cfg and cfg.attType and cfg.attType[1] then
			local attrStr=self:getAttrByType(cfg.attType[1]) or ""
			local value=cfg.lvGrow[1] or 0
			desc=getlocal("armorMatrix_desc_all",{value,attrStr})
		end
	end
	return desc
end

function armorMatrixVoApi:hasBetterTb(tankPos)
	local tab={0,0,0,0,0,0}
    local tmpValueTb={{},{},{},{},{},{}}
	local function compareById(id)
		if id then
			local mid,lv=self:getMidAndLevelById(id)
			if mid and lv then
				local cfg=self:getCfgByMid(mid)
				if cfg and cfg.part and cfg.quality then
					local tmpTb=tmpValueTb[cfg.part]
					local tmpQuality,tmpValue=0,0
					if tmpTb and tmpTb[2] then
						tmpQuality=tmpTb[2] or 0
					end
					if tmpTb and tmpTb[3] then
						tmpValue=tmpTb[3] or 0
					end
					local value=0
					if cfg.attType then
						for k,v in pairs(cfg.attType) do
							if cfg.att and cfg.att[k] and cfg.lvGrow and cfg.lvGrow[k] then
								value=cfg.att[k]+cfg.lvGrow[k]*lv
							end
						end
					end
					if tmpQuality<cfg.quality then
						tmpValueTb[cfg.part]={id,cfg.quality,value}
					elseif tmpQuality==cfg.quality then
						if tmpValue<value then
							tmpValueTb[cfg.part]={id,cfg.quality,value}
						end
					end
				end
			end
		end
	end
	local bagList=self:getBagList(false)
	for k,v in pairs(bagList) do
		compareById(v)
	end
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.used and amInfo.used[tankPos] then
		for k,v in pairs(amInfo.used[tankPos]) do
			compareById(v)
		end
	end
	-- local tmpValueTb=self:getBestArmor(tankPos)
    for i=1,6 do
        local amId
        if tmpValueTb and tmpValueTb[i] then
        	if type(tmpValueTb[i])=="table" and tmpValueTb[i][1] then
        		amId=tmpValueTb[i][1]
        	else
	        	amId=tmpValueTb[i]
	        end
        end
        if amId and amId~=0 then
        	local mid,id,lv=self:getEquipedData(tankPos,i)
        	if mid and mid~=0 and id and id~=0 then
	            local amInfo=self:getArmorMatrixInfo()
	            if amInfo and amInfo.info and amInfo.info[amId] and amInfo.info[amId][1] then
	                local amMid=amInfo.info[amId][1]
	                local amLv=amInfo.info[amId][2]
	                if amMid==mid and amLv==lv then
	                elseif amMid and amMid~=0 then
	                	tab[i]=1
	                end
	            end
	        end
        end
    end
    return tab
end

--一页显示装甲矩阵数量
function armorMatrixVoApi:perPageShowNum()
	local amCfg=self:getArmorCfg()
	if amCfg and amCfg.perPageShowNum then
		return amCfg.perPageShowNum
	else
		return 25
	end
end

--根据位置判断装配的装甲矩阵是否为空
function armorMatrixVoApi:isEmptyByPos(tankPos)
	local isEmpty=true
	local amInfo=self:getArmorMatrixInfo()
	if amInfo and amInfo.used and tankPos and amInfo.used[tankPos] then
		for k,v in pairs(amInfo.used[tankPos]) do
			if v and v~=0 then
				isEmpty=false
			end
		end
	end
	return isEmpty
end

-- 获取还有几次必中紫色装备
function armorMatrixVoApi:getLeftCountForPurple()
	if self.armorMatrixInfo.free[3] and self.armorMatrixInfo.free[3][2] then
		local num = tonumber(self.armorMatrixInfo.free[3][2])
		num = 10 - (num%10)
		return num
	else
		return 10
	end
end


function armorMatrixVoApi:getArmorData(callback)
	local function getDataSuccess(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.armor then
				if not self.armorMatrixInfo then
					require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
					self.armorMatrixInfo=armorMatrixInfoVo:new()
				end
				self.armorMatrixInfo:initWithData(sData.data.armor)
				if callback then
                    callback()
                end
			end
		end
	end

	local cmd="armor.get"
	local params={}
	local callback=getDataSuccess

	return cmd,params,callback
end

--只设置部分数据（战力引导面板）
function armorMatrixVoApi:setPartArmorData(partData)
	if not self.armorMatrixInfo then
		require "luascript/script/game/gamemodel/armorMatrix/armorMatrixInfoVo"
		self.armorMatrixInfo=armorMatrixInfoVo:new()
		self.armorMatrixInfo:initWithData(partData)
	end
end

function armorMatrixVoApi:getUsedArmorFighting()
    local attributes = {}
    if self.armorMatrixInfo and self.armorMatrixInfo.used then 
	    local att2name = {"attack","hp","accuracy","evade","crit","anticrit"}
	    local techcfg=nil
	    local rate200={"accuracy","evade","crit","anticrit"}
	    local rate100={"attack","hp"}
	    for k,v in pairs(self.armorMatrixInfo.used) do
	        local tankAttributes = {attack=0,hp=0,accuracy=0,evade=0,crit=0,anticrit=0}            
	        local tmp={}
	        if self.armorMatrixInfo.info then
		        for ak,av in pairs(v) do
		            if av~=0  then
		                local pinfo=self.armorMatrixInfo.info[av]
		                if pinfo then
			                for k,attType in ipairs(armorCfg.matrixList[pinfo[1]].attType) do
			                    local attType,attValue = tonumber(attType),0
			                    tmp[armorCfg.matrixList[pinfo[1]].quality] =(tmp[armorCfg.matrixList[pinfo[1]].quality] or 0)+1
			                    if armorCfg.attEffect[attType] == 1 then
			                        attValue = (armorCfg.matrixList[pinfo[1]].att[k] + armorCfg.matrixList[pinfo[1]].lvGrow[k] * (pinfo[2]-1)  ) / 100
			                    -- else
			                    --     attValue = (armorCfg.matrixList[pinfo[1]].att[k] + armorCfg.matrixList[pinfo[1]].lvGrow[k] * (pinfo[2]-1) )/100 
			                    end
			                    
			                    tankAttributes[att2name[attType]] =  (tankAttributes[att2name[attType]] or 0) + attValue 
			                end
			            end
		            end
		        end
		    end   
	        --套装属性
	        local addrate=0
            for tk,tv in pairs(tmp) do
                for k,v in pairs(armorCfg.matrixSuit) do
                    -- 颜色装甲
                    if tk==k then
                        for ac,av in pairs (v) do
                            if tv>=ac then 
                                addrate=addrate+av[1]
                            end
                        end
                    end
                end
            end
            if addrate>0 then
                for k,v in pairs (tankAttributes) do
                    tankAttributes[k]=v+addrate
                end
            end

	        local power=0
	        for pk,pv in pairs (tankAttributes) do
            	for k1,v1 in pairs(rate200) do
            		if pk == v1 then
            			power=power+pv*200
            			break
            		end
            	end
            	for k2,v2 in pairs(rate100) do
            		if pk == v2 then
            			power=power+pv*100
            			break
            		end
            	end
            end
	        attributes[k]=power
	    end
	end
    return attributes
end

function armorMatrixVoApi:showSelectSmallDialog(layerNum,callback,parent,showList,shopCfg,desc)
    require "luascript/script/game/scene/gamedialog/armorMatrix/armorMatrixSelectSmallDialog"
	local smallDialog=armorMatrixSelectSmallDialog:new()
	smallDialog:init(layerNum,callback,parent,showList,shopCfg,desc)
	return smallDialog
end

function armorMatrixVoApi:setShopBuyTime(time)
	self.shopBuyTimeTb = time
end

function armorMatrixVoApi:getBuyCdTime()
	if self.shopBuyTimeTb then
		return base.serverTime-self.shopBuyTimeTb-armorCfg.shopCD
	else
		return 0
	end
end

function armorMatrixVoApi:updateInfo(info)
	if self.armorMatrixInfo then
		self.armorMatrixInfo.info = info
	end
end

-- 商店兑换，如果选择升级过的方阵，则将升级的经验衰减0.8返还，跟分解返还的经验不同
function armorMatrixVoApi:getExpForShopBuy(mid,lv)
	local selfExp = self:getDecomposeExp(mid,lv)
	local cfg=self:getCfgByMid(mid)
	local deExp=cfg.decompose.exp
	return selfExp-deExp
end

-- 获取套装属性增加的带兵量
function armorMatrixVoApi:getSuitAddTroopNum()
	local troopNum = 0
	-- 计算留个位置
	for tankPos=1,6,1 do
		local suitTb=self:getMatrixSuit(tankPos)
        if suitTb then
            for k,v in pairs(suitTb) do
            	if v and v.value2 then
                    troopNum = troopNum + v.value2
                end
            end
        end
	end

	--方阵特效效果提升x%（增加类）
    local resAdd=G_addBuff("b40") or 0
    troopNum=math.floor(troopNum*(1+resAdd))
	return troopNum
end

function armorMatrixVoApi:checkArmorShopOpen()
	if self:isOpenArmorMatrix()==true and base.armorShop==1 then
		return true
	else
		return false
	end
end


