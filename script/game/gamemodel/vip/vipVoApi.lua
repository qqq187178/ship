vipVoApi=
{
	vipVo=nil,
	vipFlag=false,
	vipReward=nil,
	openDialog=nil,
	payFun=nil,
	haveLiBaoflagTb={},
	vipDailyReceiveTb={},
}

function vipVoApi:initWithData(data)
	if(self.vipVo==nil)then
		require "luascript/script/game/gamemodel/vip/vipVo"
		self.vipVo=vipVo:new()
	end
	self.vipVo:update(data)
end

--显示充值面板
--param layerNum 面板要显示的层  tabIndex 2 代表打开vip页面  其他代表打开充值页面
function vipVoApi:showRechargeDialog(layerNum,tabIndex,payFun)--
	self.payFun=payFun
	-- if G_curPlatName()=="androidlongzhong" or G_curPlatName()=="efunandroidhuashuo" or  G_curPlatName()=="efunandroid360" or (G_curPlatName()=="efunandroidtw" and G_Version~=nil and G_Version>=2) or G_curPlatName()=="androidom2" then

 --        AppStorePayment:shared():buyItemByTypeForAndroid("","","",0,1,"",base.curZoneID,"","");
 --        do
 --            return
 --        end
 --    end

    --如果充值面板已经打开则不再重复打开
    if self.openDialog ~= nil then
    	if tabIndex~=2 then
	    	self.openDialog:displayRecharge()
	    else
	    	self.openDialog:displayVip()
    	end
    	do
    	  return
    	end
    end

    print("打开充值面板：",layerNum,tabIndex)
	
	-- 充值界面修改设计 
    if(base.monthlyCardOpen==1 and platCfg.monthlyCardCfg[G_curPlatName()])then
    	if base.heroSwitch==1 and base.vipshop==1 then
			if G_isPressedPkg()==false then
		        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
		    else
		    end
	        if vipVoApi:getVipFlag()==false then
	            local function callback(fn,data)
	                local ret,sData=base:checkServerData(data)
	                if ret==true then
		                if sData and sData.data and sData.data.vipRewardCfg then
		                    vipVoApi:setVipReward(sData.data.vipRewardCfg)
		                    local vf = vipVoApi:getVf(vf)
		                    for k,v in pairs(vf) do
		                        vipVoApi:setRealReward(v)
		                    end                
		                    vipVoApi:setVipFlag(true)
		                    require "luascript/script/game/scene/gamedialog/vipDialog/vipRechargeDialogNew"
		                    local vrd = vipRechargeDialogNew:new()
							-- -- 显示充值页面
					        if tabIndex~=2 then
						    	vrd:displayRecharge()
						    else
						    	vrd:displayVip()
					    	end
							local tbArr={getlocal("gem"),getlocal("vip_monthlyCard")}
							local vd = vrd:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("buyGemsTiTle"),true,layerNum)
					        if vd~=nil then
					            sceneGame:addChild(vd,layerNum)
					            self.openDialog = vrd
					        end
		                end              
	                end            
	            end
	            socketHelper:vipgiftreward(callback)
	        else
	            require "luascript/script/game/scene/gamedialog/vipDialog/vipRechargeDialogNew"
				local vrd = vipRechargeDialogNew:new()
				-- -- 显示充值页面
		        if tabIndex~=2 then
			    	vrd:displayRecharge()
			    else
			    	vrd:displayVip()
		    	end
				local tbArr={getlocal("gem"),getlocal("vip_monthlyCard")}
				local vd = vrd:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("buyGemsTiTle"),true,layerNum)
		        if vd~=nil then
		            sceneGame:addChild(vd,layerNum)
		            self.openDialog = vrd
		        end
	        end
	    else
	        require "luascript/script/game/scene/gamedialog/vipDialog/vipRechargeDialogNew"
			local vrd = vipRechargeDialogNew:new()
			-- -- 显示充值页面
	        if tabIndex~=2 then
		    	vrd:displayRecharge()
		    else
		    	vrd:displayVip()
	    	end
			local tbArr={getlocal("gem"),getlocal("vip_monthlyCard")}
			local vd = vrd:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("buyGemsTiTle"),true,layerNum)
	        if vd~=nil then
	            sceneGame:addChild(vd,layerNum)
	            self.openDialog = vrd
	        end
	    end
	else
		if base.heroSwitch==1 and base.vipshop==1 then
			if G_isPressedPkg()==false then
		        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
		    else
		    end
	        if vipVoApi:getVipFlag()==false then
	            local function callback(fn,data)
	              local ret,sData=base:checkServerData(data)
	              if ret==true then
	                if sData and sData.data and sData.data.vipRewardCfg then
	                    vipVoApi:setVipReward(sData.data.vipRewardCfg)
	                    local vf = vipVoApi:getVf(vf)
	                    for k,v in pairs(vf) do
	                        vipVoApi:setRealReward(v)
	                    end                
	                    vipVoApi:setVipFlag(true)
                        require "luascript/script/game/scene/gamedialog/vipDialog/vipAndRechargeDialog"
	                    local vrd = vipAndRechargeDialog:new()
						local vipTitle = "buyGemsTiTle"
	                    if tabIndex~=2 then
					    	vrd:displayRecharge()
					    else
					    	vrd:displayVip()
							vipTitle = "vipTitle"
						end
	                  local vd = vrd:init("panelBg.png",true,CCSizeMake(600,1000),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal(vipTitle),true,layerNum)
	                  if vd~=nil then
	                      sceneGame:addChild(vd,layerNum)
	                      self.openDialog = vrd
	                  end                
	                end              
	              end            
	            end
	            socketHelper:vipgiftreward(callback)
	        else
                require "luascript/script/game/scene/gamedialog/vipDialog/vipAndRechargeDialog"
	            local vrd = vipAndRechargeDialog:new()
				local vipTitle = "buyGemsTiTle"
	            if tabIndex~=2 then
			    	vrd:displayRecharge()
			    else
			    	vrd:displayVip()
					vipTitle = "vipTitle"
		    	end
	            local vd = vrd:init("panelBg.png",true,CCSizeMake(600,1000),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal(vipTitle),true,layerNum)
	            if vd~=nil then
	                sceneGame:addChild(vd,layerNum)
	                self.openDialog = vrd
	            end
	        end
	    else
		        require "luascript/script/game/scene/gamedialog/vipDialog/vipAndRechargeDialog"
	        local vrd = vipAndRechargeDialog:new()
	        -- -- 显示充值页面
	        if tabIndex~=2 then
		    	vrd:displayRecharge()
		    else
		    	vrd:displayVip()
	    	end
			local vd = vrd:init("panelBg.png",true,CCSizeMake(600,1000),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("buyGemsTiTle"),true,layerNum)
	        if vd~=nil then
	            sceneGame:addChild(vd,layerNum)
	            self.openDialog = vrd
	        end
	    end
	end
end


function vipVoApi:clearOpenDialog()
	self.openDialog = nil 
	--这里不能删除，因为在一些活动界面打开时跳转到充值界面，然后关闭充值界面后再在活动页面进行切换时会出现图片缺失的Bug
	-- if base.heroSwitch==1 and base.vipshop==1 then
 --        if G_isPressedPkg()==false then
	--         CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
	--         CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage.pvr.ccz")
	--     else
	--     end
	-- end
end

--去充值
--param index: 要充值的档次
--param layerNum: 因为会弹出smalldialog, 所以需要一个smalldialog的layerNum
--param specialFlag: 原来的代码太乱, 有一个特殊处理的逻辑没法重构, 只能在这里新增一个参数来处理
--productID 国内iOS绑定付费点
function vipVoApi:gotoRecharge(index,layerNum,specialFlag,productID,giftName)
	print("gotoRecharge.......")
    if self.payFun then
    	self.payFun()
    	self.payFun=nil
    end
	local curPlatformName = G_curPlatName()
	if base.isPayOpen==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
		do return end
	end

	local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
	if tmpStoreCfg==nil then
		tmpStoreCfg=localCfg
	end
	global.rechargeFailedNoticed=false --如果充值失败了是否要弹出失败面板 false:弹出  true:不弹
	local sortCfg=playerCfg.recharge.indexSort
	if sortCfg[index] then
		--统计充值
		local  mPrice=tmpStoreCfg["money"][GetMoneyName()][index]

		if G_curPlatName()~="0" and G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047" then
	        if G_judgeEncryption(index,mPrice)==true then
				do return end
			end
	    end
		
		
		statisticsHelper:recharge("orderId",tonumber(mPrice),tonumber(sortCfg[index]),"appStore")
			CCUserDefault:sharedUserDefault():setStringForKey("UserOrderInfo",mPrice..","..sortCfg[index])
			CCUserDefault:sharedUserDefault():flush()

		if PlatformManage~=nil then --判断是否存在PlatformManage类
			if G_isIOS() then
				
				if platCfg.platSureBuy[G_curPlatName()]~=nil then									
					local function callBack()
						deviceHelper:luaPrint("ios common buy start");
						local productName=getlocal("tk_gold_"..sortCfg[index].."_desc")
						local mPrice=tonumber(tmpStoreCfg["money"][GetMoneyName()][tonumber(index)])
                        local addgold=tonumber(tmpStoreCfg["gold"][tonumber(index)])
						local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
						if platLanTb~=nil then
							productName=getlocal("daily_award_tip_3",{addgold})
						end
                        
                        if G_curPlatName()=="9007001" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023" then
                            productName=tostring(addgold).."gems"
                        end
                       local itemId="tk_gold_"..sortCfg[index]
                        if platCfg.platPaymentItemID[G_curPlatName()]~=nil then 
                            if type(platCfg.platPaymentItemID[G_curPlatName()])=="table" then
                                itemId=platCfg.platPaymentItemID[G_curPlatName()][tonumber(index)]
                            elseif type(platCfg.platPaymentItemID[G_curPlatName()])=="string" and platCfg.platPaymentItemID[G_curPlatName()]~="" then
                                itemId=platCfg.platPaymentItemID[G_curPlatName()]..sortCfg[index]
                            end
                        end
						local buy_ext1=""..itemId
						local buy_ext2=""
						local buy_ext3=""
                        
                        if specialFlag==1 then  --俄罗斯安卓第三方支付按钮
                            if curPlatformName=="9009001" then
                                buy_ext2 = "1"
                            end
                        end
                        local paymentflag=tostring(base.isPay1Open)
                        if G_curPlatName()=="9007001" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010"  or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"  then
                            if base.isPay1Open==0 then
                                paymentflag="500039"
                            elseif base.isPay1Open==1 then
                                paymentflag="500040"
                                if G_curPlatName()=="9007023" and G_Version>=15 then
                                    paymentflag="300033"
                                end
                            end
                        end

                        -- 充值不给钻石，给礼包的活动用
                        if giftName then
                        	productName=giftName
                        end
						local tmpTb={}
						tmpTb["action"]="buyItemByTypeForIOS"
						tmpTb["parms"]={}
						tmpTb["parms"]["itemIndex"]=sortCfg[index]
						tmpTb["parms"]["itemid"]=itemId
						tmpTb["parms"]["name"]=productName
						tmpTb["parms"]["desc"]=""
						tmpTb["parms"]["price"]=mPrice
						tmpTb["parms"]["count"]=1
						tmpTb["parms"]["pic"]=""
						tmpTb["parms"]["zoneid"]=tostring(base.curZoneID)
						tmpTb["parms"]["currency"]=GetMoneyName()
						tmpTb["parms"]["ext1"]=buy_ext1
						tmpTb["parms"]["ext2"]=buy_ext2
						tmpTb["parms"]["ext3"]=buy_ext3
                        tmpTb["parms"]["addgold"]=tostring(addgold)

                        tmpTb["parms"]["paymentFlag"]=paymentflag

                        local itemlist={}
                        if platCfg.platPaymentItemID[G_curPlatName()]~=nil and type(platCfg.platPaymentItemID[G_curPlatName()])=="table" then 
                        	for k,v in pairs(platCfg.platPaymentItemID[G_curPlatName()]) do
                        		itemlist["item"..k]=v
                        	end
                        end

                        tmpTb["parms"]["platitemlist"]=G_Json.encode(itemlist)
						local cjson=G_Json.encode(tmpTb)
						deviceHelper:luaPrint("ios common buy parms:"..cjson);
						G_accessCPlusFunction(cjson)
						deviceHelper:luaPrint("ios common buy end");
					end
					local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
					local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(index)]
					local moneyStr =getlocal("buyGemsPrice",{mType,mPrice})
					if G_isKakao()==true then
						moneyStr =getlocal("buyGemsPrice",{mPrice,mType})
					end

					local goldNum=tmpStoreCfg["gold"][tonumber(index)]
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuy",{moneyStr,goldNum}),nil,layerNum+1)
				else
					print("ios common buy start");
					local productName=getlocal("tk_gold_"..sortCfg[index].."_desc")
					local mPrice=tonumber(tmpStoreCfg["money"][GetMoneyName()][tonumber(index)])
                    local addgold=tonumber(tmpStoreCfg["gold"][tonumber(index)])
					local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
					if platLanTb~=nil then
						productName=getlocal("daily_award_tip_3",{addgold})
					end
                    if G_curPlatName()=="9007001" or G_curPlatName()=="9007006"  or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"  then  --日本第三方支付
                        productName=tostring(addgold).."gems"
                    end
                    local itemId="tk_gold_"..sortCfg[index]
                    if platCfg.platPaymentItemID[G_curPlatName()]~=nil then 
                        if type(platCfg.platPaymentItemID[G_curPlatName()])=="table" then
                            itemId=platCfg.platPaymentItemID[G_curPlatName()][tonumber(index)]
                        elseif type(platCfg.platPaymentItemID[G_curPlatName()])=="string" and platCfg.platPaymentItemID[G_curPlatName()]~="" then
                            itemId=platCfg.platPaymentItemID[G_curPlatName()]..sortCfg[index]
                        end
                    end
                    if productID~=nil and productID~="" then
                        itemId=productID
                       -- productName=self:getProductName(itemId)
                    end
					local buy_ext1=""..itemId
					local buy_ext2=""
					local buy_ext3=""
                    
                    if specialFlag==1 then  --俄罗斯安卓第三方支付按钮
                        if curPlatformName=="9009001"  then
                            buy_ext2 = "1"
                        end
                    end
                    local paymentflag=tostring(base.isPay1Open)


                    if G_curPlatName()=="9007001" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015"  or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"   then
                        if base.isPay1Open==0 then
                            paymentflag="500039"
                        elseif base.isPay1Open==1 then
                            paymentflag="500040"
                            if G_curPlatName()=="9007023" and G_Version>=15 then
                                paymentflag="300033"
                            end
                        end
                    end
					--local itemId="tk_gold_"..sortCfg[index]
                    local curZoneid=base.curZoneID
                    if G_is3KwanPlat()==true then
                        if(base.curOldZoneID and tonumber(base.curOldZoneID)>0 and base.curOldZoneID~=base.curZoneID)then
                            curZoneid = tostring(base.curOldZoneID);
                        end
                    end
                    if giftName then
                    	productName=giftName
                    end
					local tmpTb={}
					tmpTb["action"]="buyItemByTypeForIOS"
					tmpTb["parms"]={}
					tmpTb["parms"]["itemIndex"]=sortCfg[index]
					tmpTb["parms"]["itemid"]=itemId
					tmpTb["parms"]["name"]=productName
					tmpTb["parms"]["desc"]=""
					tmpTb["parms"]["price"]=mPrice
					tmpTb["parms"]["count"]=1
					tmpTb["parms"]["pic"]=""
					tmpTb["parms"]["zoneid"]=curZoneid
					tmpTb["parms"]["currency"]=GetMoneyName()
					tmpTb["parms"]["ext1"]=buy_ext1
					tmpTb["parms"]["ext2"]=buy_ext2
					tmpTb["parms"]["ext3"]=buy_ext3
                    tmpTb["parms"]["addgold"]=tostring(addgold)
                    tmpTb["parms"]["paymentFlag"]=paymentflag
                    local itemlist={}
                    if platCfg.platPaymentItemID[G_curPlatName()]~=nil and type(platCfg.platPaymentItemID[G_curPlatName()])=="table" then 
                    	for k,v in pairs(platCfg.platPaymentItemID[G_curPlatName()]) do
                    		itemlist["item"..k]=v
                    	end
                    end
                    if  G_curPlatName()=="0" or G_curPlatName()=="9002002" then
                        local bindIDcfg=self:getBindProductIDCfg()
                        local i=7
                        for k,v in pairs(bindIDcfg) do
                            if k then
                                print("itemlist...",k,v,i)
                                itemlist["item"..i]=k
                                i=i+1

                            end
                        end
                    end
                    tmpTb["parms"]["platitemlist"]=G_Json.encode(itemlist)

					local cjson=G_Json.encode(tmpTb)
					deviceHelper:luaPrint("ios common buy parms:"..cjson);
					G_accessCPlusFunction(cjson)
					print("ios common buy end");
				end
			else
				if platCfg.platSureBuy[G_curPlatName()]~=nil then
					local function callBack()
						local ext1=""
						--local itemId="tk_gold_"..sortCfg[index]
                        
                        local itemStr=""
                        local itemId=itemStr..sortCfg[index]
                        if platCfg.platPaymentItemID[curPlatformName]~= nil then
                            if type(platCfg.platPaymentItemID[curPlatformName])=="table" then
                                if curPlatformName=="9007002" or G_curPlatName()=="9007012" or curPlatformName=="9009002" or curPlatformName=="9009005" or curPlatformName=="9011001" or curPlatformName=="9011003" or curPlatformName=="9011004" or curPlatformName=="9011005" or G_curPlatName()=="9011006"  or curPlatformName=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" or curPlatformName=="9013002" or curPlatformName=="9014002"  or G_curPlatName()=="9014005" then
                                    itemId=platCfg.platPaymentItemID[G_curPlatName()][tonumber(index)]
                                else
                                    local thetmpTb={}
                                    thetmpTb["action"]="getChannel"
                                    local thecjson=G_Json.encode(thetmpTb)
                                    local thechannelid = G_accessCPlusFunction(thecjson)
                                    local channelID
                                    if thechannelid~=nil and thechannelid~="" then
                                        if string.find(thechannelid,"_") ~=nil then
                                            channelID=Split(thechannelid,"_")[1]
                                        else
                                            channelID=thechannelid
                                        end
                                    end
                                    if channelID and platCfg.platPaymentItemID[curPlatformName][channelID]~=nil then
                                        itemId=platCfg.platPaymentItemID[curPlatformName][channelID][tonumber(index)]
                                    else
                                        itemId=itemStr..sortCfg[index]
                                    end
                                end
                            elseif type(platCfg.platPaymentItemID[curPlatformName])=="string" then
                                itemStr=platCfg.platPaymentItemID[curPlatformName]
                                itemId=itemStr..sortCfg[index]
                            end
                        end

						local itemDesc=getlocal(itemId.."_desc")
						local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(index)]
                        
                        local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
						if platLanTb~=nil then
							local payCfg=G_getPayCfg("platCfgStoreCfg")
							itemDesc=getlocal("daily_award_tip_3",{payCfg["gold"][index]})
						end
                        
                        if G_curPlatName()=="9003001" then
                            local thetmpTb={}
                            thetmpTb["action"]="getChannel"
                            local thecjson=G_Json.encode(thetmpTb)
                            local thechannelid = G_accessCPlusFunction(thecjson)
                            local channelID
                            if thechannelid~=nil and thechannelid~="" then
                                if string.find(thechannelid,"_") ~=nil then
                                    channelID=Split(thechannelid,"_")[1]
                                else
                                    channelID=thechannelid
                                end
                            end
                            if channelID and channelID=="97" then
                                itemDesc=tostring(mPrice)..getlocal("sample_prop_name_1521")
                            end
                        end


						local theGoldNum=tmpStoreCfg["gold"][index]
						ext2 = theGoldNum
                        local payPluginId=""
                        if base.isAndroidPay and tonumber(base.isAndroidPay)>0 then
                            if platCfg.platCfgPayPluginId and platCfg.platCfgPayPluginId[G_curPlatName()] and platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)] then
                                payPluginId=platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)]
                            end
                        end						
                        if specialFlag==1 then  --俄罗斯安卓第三方支付按钮
                            ext1 = "1"
                        elseif specialFlag==2 then
                            ext1 = "2"
						end
                        
                        local currency=GetMoneyName()
                        -- 充值不给钻石，给礼包的活动用
                        if giftName then
                            itemDesc=giftName
                        end

						AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,payPluginId,base.curZoneID,ext1,ext2);
					end
						
					local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
					local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(index)]
					local moneyStr =getlocal("buyGemsPrice",{mType,mPrice})
					if G_isKakao() then
						moneyStr =getlocal("buyGemsPrice",{mPrice,mType})
					end
					local goldNum=tmpStoreCfg["gold"][tonumber(index)]
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuy",{moneyStr,goldNum}),nil,layerNum+1)
				else
					local ext1=""
                    local itemStr=""
                    local itemId=itemStr..sortCfg[index]
                    if platCfg.platPaymentItemID[curPlatformName]~= nil then
                        if type(platCfg.platPaymentItemID[curPlatformName])=="table" then
                            if curPlatformName=="9007002" or G_curPlatName()=="9007012" or curPlatformName=="9009002" or curPlatformName=="9009005" or curPlatformName=="9011001" or curPlatformName=="9011003" or curPlatformName=="9011004" or curPlatformName=="9011005" or G_curPlatName()=="9011006"  or curPlatformName=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" or curPlatformName=="9013002" or curPlatformName=="9014002"  or G_curPlatName()=="9014005" or curPlatformName=="9016001" or curPlatformName=="9001007" then
                                itemId=platCfg.platPaymentItemID[G_curPlatName()][tonumber(index)]
                            else
                                local thetmpTb={}
                                thetmpTb["action"]="getChannel"
                                local thecjson=G_Json.encode(thetmpTb)
                                local thechannelid = G_accessCPlusFunction(thecjson)
                                local channelID
                                if thechannelid~=nil and thechannelid~="" then
                                    if string.find(thechannelid,"_") ~=nil then
                                        channelID=Split(thechannelid,"_")[1]
                                    else
                                        channelID=thechannelid
                                    end
                                end
                                if channelID and platCfg.platPaymentItemID[curPlatformName][channelID]~=nil then
                                    itemId=platCfg.platPaymentItemID[curPlatformName][channelID][tonumber(index)]
                                else
                                    itemId=itemStr..sortCfg[index]
                                end
                            end
                        elseif type(platCfg.platPaymentItemID[curPlatformName])=="string" then
                            itemStr=platCfg.platPaymentItemID[curPlatformName]
                            itemId=itemStr..sortCfg[index]
                        end
                    end
					local itemDesc=getlocal(itemId.."_desc")
					local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(index)]
                    
                    local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
					if platLanTb~=nil then
						local payCfg=G_getPayCfg("platCfgStoreCfg")
						itemDesc=getlocal("daily_award_tip_3",{payCfg["gold"][index]})
					end

                    if G_curPlatName()=="9003001" then
                            local thetmpTb={}
                            thetmpTb["action"]="getChannel"
                            local thecjson=G_Json.encode(thetmpTb)
                            local thechannelid = G_accessCPlusFunction(thecjson)
                            local channelID
                            if thechannelid~=nil and thechannelid~="" then
                                if string.find(thechannelid,"_") ~=nil then
                                    channelID=Split(thechannelid,"_")[1]
                                else
                                    channelID=thechannelid
                                end
                            end
                            if channelID and channelID=="97" then
                                itemDesc=tostring(mPrice)..getlocal("sample_prop_name_1521")
                            end
                        end



					local theGoldNum=tmpStoreCfg["gold"][index]
					ext2 = theGoldNum
                    local payPluginId=""
                    local isAndroidPay=base.isAndroidPay
                    deviceHelper:luaPrint("isAndroidPay...."..isAndroidPay)
                    if base.isAndroidPay and tonumber(base.isAndroidPay)>0 then
                        if platCfg.platCfgPayPluginId and platCfg.platCfgPayPluginId[G_curPlatName()] and platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)] then
                        deviceHelper:luaPrint("platCfgPayPluginId....")
                            payPluginId=platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)]
                            deviceHelper:luaPrint("platCfgPayPluginId...."..payPluginId)
                        end
                    end
                    deviceHelper:luaPrint("payPluginId...."..payPluginId)
					if specialFlag==1 then  --俄罗斯安卓第三方支付按钮
                        ext1 = "1"
                    elseif specialFlag==2 then
                        ext1 = "2"
					end

					local currency=GetMoneyName()

                    local zoneid=base.curZoneID
                    if G_is3KwanPlat()==true or G_curPlatName()=="9004032" then
                        if(base.curOldZoneID and tonumber(base.curOldZoneID)>0 and base.curOldZoneID~=base.curZoneID)then
                            zoneid = tostring(base.curOldZoneID);
                        end
                    end
                    deviceHelper:luaPrint("nowZoneid.....:"..tostring(zoneid))
                    -- 充值不给钻石，给礼包的活动用
                    -- 充值不给钻石，给礼包的活动用
                    if giftName then
                        itemDesc=giftName
                    end
                    deviceHelper:luaPrint("vipvoapi itemDesc giftName.....:"..itemDesc)
					AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,payPluginId,zoneid,ext1,ext2);
				end
			end
		else
			AppStorePayment:shared():buyItemByType(tonumber(sortCfg[index]))
		end
	end
end

--德国额外的需求，月卡，6档支付额外加了一个特殊的 ss_tk_gold_01
function vipVoApi:gotoRecharge_forGer(itemId2, productName2)
	--动态参数列表，为以后其他类似需求预留扩展
	require "luascript/script/config/gameconfig/dylbCfg"
	local moneyNum=dylbCfg.moneyTb[GetMoneyName()] or 30.99
    local parmTb={mPrice=moneyNum,addgold="0",itemId="ss_tk_gold_101",productName="ac_subscribe_title"}

    -- if moneyNum2 then
    -- 	parmTb.mPrice=tonumber(moneyNum2)
    -- end
    if itemId2 then
    	parmTb.itemId=itemId2
    end
    if productName2 then
    	parmTb.productName=productName2
    end

	local curPlatformName = G_curPlatName()
	if base.isPayOpen==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
		do return end
	end

	global.rechargeFailedNoticed=false --如果充值失败了是否要弹出失败面板 false:弹出  true:不弹
	
	if PlatformManage~=nil then --判断是否存在PlatformManage类
		if G_isIOS() then
			print("ios common buy start");
			local productName=getlocal(parmTb.productName)
			local mPrice=parmTb.mPrice--现金
            local addgold=parmTb.addgold--游戏钻石
            local itemId=parmTb.itemId
            local curZoneid=base.curZoneID

			local tmpTb={}
			tmpTb["action"]="buyItemByTypeForIOS"
			tmpTb["parms"]={}
			tmpTb["parms"]["itemIndex"]=""--德国没有用
			tmpTb["parms"]["itemid"]=itemId
			tmpTb["parms"]["name"]=productName
			tmpTb["parms"]["desc"]=""
			tmpTb["parms"]["price"]=mPrice
			tmpTb["parms"]["count"]=1
			tmpTb["parms"]["pic"]=""
			tmpTb["parms"]["zoneid"]=curZoneid
			tmpTb["parms"]["currency"]=GetMoneyName()
			tmpTb["parms"]["ext1"]=itemId
			tmpTb["parms"]["ext2"]=""
			tmpTb["parms"]["ext3"]=""
            tmpTb["parms"]["addgold"]=tostring(addgold)
            tmpTb["parms"]["paymentFlag"]=tostring(base.isPay1Open)--日本支付方式修改
            local itemlist={}
            
            tmpTb["parms"]["platitemlist"]=G_Json.encode(itemlist)

			local cjson=G_Json.encode(tmpTb)
			deviceHelper:luaPrint("ios common buy parms:"..cjson);
			G_accessCPlusFunction(cjson)
			print("ios common buy end")
		else
			local ext1=""
            local itemId=parmTb.itemId
			local itemDesc=getlocal(parmTb.productName)
			local mPrice=parmTb.mPrice
			local ext2 = parmTb.addgold
            local payPluginId=""
            local curZoneid=base.curZoneID
			local currency=GetMoneyName()

deviceHelper:luaPrint("android yueka buy:"..itemId..itemDesc..mPrice..ext2..curZoneid..currency)

			AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,payPluginId,curZoneid,ext1,ext2);
		end
	else
		-- AppStorePayment:shared():buyItemByType(tonumber(sortCfg[index]))
	end
end

--购买月卡
function vipVoApi:buyMonthlyCard(layerNum)
	local curPlatformName = G_curPlatName()
	local cardCfg=platCfg.monthlyCardCfg[curPlatformName]
	if(cardCfg==nil or base.monthlyCardBuyOpen~=1)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),28)
		do return end
	end
	local leftDays=self:getMonthlyCardLeftDays()
	if(leftDays>cardCfg.effectiveDays)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_monthlyCard_error1",{cardCfg.effectiveDays}),28)
		do return end
	end
	if base.isPayOpen==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
		do return end
	end

	global.rechargeFailedNoticed=false --如果充值失败了是否要弹出失败面板 false:弹出  true:不弹
	--统计充值
	local mPrice=cardCfg["money"][GetMoneyName()]
	statisticsHelper:recharge("orderId",tonumber(mPrice),tonumber(cardCfg.id),"appStore")
		CCUserDefault:sharedUserDefault():setStringForKey("UserOrderInfo",mPrice..",7")
		CCUserDefault:sharedUserDefault():flush()

	if PlatformManage~=nil then --判断是否存在PlatformManage类
		if G_isIOS() then
			if curPlatformName=="2" or curPlatformName=="5" or G_curPlatName()=="45" then --为0 是appstore平台支付 2:yeahmobi
				AppStorePayment:shared():buyItemByType(tonumber(cardCfg.id))
			elseif curPlatformName=="1" then --为1 是快用平台支付
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			elseif curPlatformName=="3" or curPlatformName=="4"  then --3 是EFUNios平台支付
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			elseif curPlatformName=="6" then --91
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			elseif curPlatformName=="7" then --pp
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			elseif curPlatformName=="8" then --TBT
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			elseif curPlatformName=="9" or curPlatformName=="10" then --飞流越狱
				--不上军需卡功能, 代码删掉了, 以后上的时候再加
			else
				if platCfg.platSureBuy[G_curPlatName()]~=nil then									
					local function callBack()
						deviceHelper:luaPrint("ios common buy start");
						local productName=getlocal("vip_monthlyCard")
						local mPrice=tonumber(cardCfg["money"][GetMoneyName()])
						local buy_ext1=""
						local buy_ext2=""
						local buy_ext3=""
						local itemId="tk_gold_"..cardCfg.id
						local tmpTb={}
						tmpTb["action"]="buyItemByTypeForIOS"
						tmpTb["parms"]={}
						tmpTb["parms"]["itemIndex"]=cardCfg.id
						tmpTb["parms"]["itemid"]=itemId
						tmpTb["parms"]["name"]=productName
						tmpTb["parms"]["desc"]=""
						tmpTb["parms"]["price"]=mPrice
						tmpTb["parms"]["count"]=1
						tmpTb["parms"]["pic"]=""
						tmpTb["parms"]["zoneid"]=tostring(base.curZoneID)
						tmpTb["parms"]["currency"]=GetMoneyName()
						tmpTb["parms"]["ext1"]=buy_ext1
						tmpTb["parms"]["ext2"]=buy_ext2
						tmpTb["parms"]["ext3"]=buy_ext3
						local cjson=G_Json.encode(tmpTb)
						deviceHelper:luaPrint("ios common buy parms:"..cjson);
						G_accessCPlusFunction(cjson)
						deviceHelper:luaPrint("ios common buy end");
					end
					local payCfg=G_getPayCfg("platCfgStoreCfg")
					local mType=payCfg["moneyType"][GetMoneyName()]
					local mPrice=cardCfg["money"][GetMoneyName()]
					local moneyStr=getlocal("buyGemsPrice",{mType,mPrice})
					if G_isKakao()==true then
						moneyStr =getlocal("buyGemsPrice",{mPrice,mType})
					end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuy_monthlyCard",{moneyStr}),nil,layerNum+1)
				else
					deviceHelper:luaPrint("ios common buy start");
					local productName=getlocal("vip_monthlyCard")
					local mPrice=tonumber(cardCfg["money"][GetMoneyName()])
					local buy_ext1=""
					local buy_ext2=""
					local buy_ext3=""
					local itemId="tk_gold_"..cardCfg.id
					local tmpTb={}
					tmpTb["action"]="buyItemByTypeForIOS"
					tmpTb["parms"]={}
					tmpTb["parms"]["itemIndex"]=cardCfg.id
					tmpTb["parms"]["itemid"]=itemId
					tmpTb["parms"]["name"]=productName
					tmpTb["parms"]["desc"]=""
					tmpTb["parms"]["price"]=mPrice
					tmpTb["parms"]["count"]=1
					tmpTb["parms"]["pic"]=""
					tmpTb["parms"]["zoneid"]=tostring(base.curZoneID)
					tmpTb["parms"]["currency"]=GetMoneyName()
					tmpTb["parms"]["ext1"]=buy_ext1
					tmpTb["parms"]["ext2"]=buy_ext2
					tmpTb["parms"]["ext3"]=buy_ext3
					local cjson=G_Json.encode(tmpTb)
					deviceHelper:luaPrint("ios common buy parms:"..cjson);
					G_accessCPlusFunction(cjson)
					deviceHelper:luaPrint("ios common buy end");
				end
			end
		else
			if platCfg.platSureBuy[G_curPlatName()]~=nil then
				local function callBack()
					local ext1=""
                    local itemStr=""
                    if platCfg.platPaymentItemID[curPlatformName]~= nil then
                        itemStr=platCfg.platPaymentItemID[curPlatformName]
                    end
					local itemId=itemStr..cardCfg.id
					local itemDesc=getlocal(itemId.."_desc")
					local mPrice=tonumber(cardCfg["money"][GetMoneyName()])

					local theGoldNum=cardCfg["goldFirst"]
					ext2 = theGoldNum
                    local currency=GetMoneyName()
					AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,"",base.curZoneID,ext1,ext2);
				end
				
				local payCfg=G_getPayCfg("platCfgStoreCfg")
				local mType=payCfg["moneyType"][GetMoneyName()]
				local mPrice=tonumber(cardCfg["money"][GetMoneyName()])
				local moneyStr=getlocal("buyGemsPrice",{mType,mPrice})
				if G_isKakao()==true then
					moneyStr =getlocal("buyGemsPrice",{mPrice,mType})
				end
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuy_monthlyCard",{moneyStr}),nil,layerNum+1)
			else
				local ext1=""
                local itemStr=""
                if platCfg.platPaymentItemID[curPlatformName]~= nil then
                    itemStr=platCfg.platPaymentItemID[curPlatformName]
                end
				local itemId=itemStr..cardCfg.id
				local itemDesc=getlocal(itemId.."_desc")
				local mPrice=tonumber(cardCfg["money"][GetMoneyName()])

				local theGoldNum=cardCfg["goldFirst"]
				ext2 = theGoldNum
                local currency=GetMoneyName()
                local zoneid=base.curZoneID
                if G_curPlatName()=="9004032" then
                    if(base.curOldZoneID and tonumber(base.curOldZoneID)>0 and base.curOldZoneID~=base.curZoneID)then
                        zoneid = tostring(base.curOldZoneID);
                    end
                end
				AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,"",zoneid,ext1,ext2);
			end
		end
	else
		--不上军需卡功能, 代码删掉了, 以后上的时候再加
	end
end

--获取月卡剩余的天数
function vipVoApi:getMonthlyCardLeftDays()
	if(self.vipVo==nil)then
		return 0
	end
	local expireTime=self.vipVo.monthlyCardExpireTime
	local todayST=G_getWeeTs(base.serverTime)
	local leftSeconds=expireTime - todayST
	local leftDays=math.ceil(leftSeconds/86400)
	if(leftDays>0)then
		return leftDays
	else
		return 0
	end
end

--检查当前是否可以领取月卡
function vipVoApi:checkCanGetMonthlyCardReward()
	local todayST=G_getWeeTs(base.serverTime)
	if(self.vipVo==nil)then
		return false
	end
	if(self.vipVo.monthlyCardExpireTime>todayST and self.vipVo.monthlyCardLastGet<todayST)then
		return true
	else
		return false
	end
end

--领取月卡奖励
function vipVoApi:getMonthlyCardReward(callBack)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret==true)then
			if(callBack~=nil)then
				callBack()
			end
		end
	end
	socketHelper:getMonthlyCardReward(onRequestEnd)
end

--支付成功的回调, 收到后台推来的消息, 从global挪到这里面来
--param result 后台推来的消息
function vipVoApi:onPayment(result)
	local beforeGems=playerVoApi:getGems()
	-- 天天基金活动总基金
	local beforeFund = playerVoApi:getAllFund()
	base:formatPlayerData(result)
	if result.ret==0 or result.ret==-128 then
		base:reSetSendPayParms()
		if(base.monthlyCardOpen==1 and platCfg.monthlyCardCfg[G_curPlatName()] and result.data.payment and tonumber(result.data.payment.num)==platCfg.monthlyCardCfg[G_curPlatName()].goldFirst)then
		elseif result.data and result.data.payment and result.data.payment.num and tonumber(result.data.payment.num)==0 then
		else
			local buyNum = tonumber(result.data.payment.num or 0)
			local sendNum = tonumber(result.data.payment.sendNum or 0)
			local buyStr = ""
			if sendNum > 0 then
				buyStr = getlocal("activity_scfb_buyGemsPrompt",{buyNum, sendNum})
			else
				buyStr = getlocal("buyGoldSuccess",{buyNum})
			end
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),buyStr,nil,G_getLS(20, 18))
		end
		eventDispatcher:dispatchEvent("user.pay",result.data.payment)
		--刷新首充
		eventDispatcher:dispatchEvent("recharge_first_refresh")
		--统计充值成功

		-- local nowFund = playerVoApi:getAllFund()
		-- if nowFund < beforeFund then
  --           local message={key="ac_ttjj_tab14",param={playerVoApi:getPlayerName(),result.data.payment.amount}}
  --           chatVoApi:sendSystemMessage(message)
		-- end

		-- if result.data and result.data.dybjj then
		-- 	local acDybjjVo = dailyActivityVoApi:getActivityVo("dybjj")
		--     if acDybjjVo ~= nil and base.dybjj==1 then
		--         eventDispatcher:dispatchEvent("pay.dybjj", {result.data.dybjj.product_name})
		--     end
		-- end

	    if result.data and result.data.buff and result.data.buff.mbuff then -- buff
	        --{st开始时间,b生效建筑(有可能没有),id-buffid,et结束时间}
	        base.allBuff=result.data.buff.mbuff
	    end

	    -- 当关闭开关的时候，清空所有buff
	    if base.dybjj==0 then
	        base.allBuff={}
	    end
		
		if result.data.payment~=nil then
			local GoodsCount=result.data.payment.GoodsCount
			local num=result.data.payment.num
			local itemId=result.data.payment.itemId
			local orderId=result.data.payment.orderId
			local amount=result.data.payment.amount

			--G_dayin(result)
			--print("slfjlsdjflsdjflsdjfldsjfls", itemId)
			if itemId then
				local idx=string.sub(itemId,-1)
				-- print("idx...", idx, tonumber(idx))
				if idx and tonumber(idx) then
					G_sendGerEvent("e9000", tonumber(idx))
				end
			end
			
			if(base.monthlyCardOpen==1 and tonumber(num)==platCfg.monthlyCardCfg[G_curPlatName()].goldFirst)then
			else
				activityVoApi:updateByRecharge(num,amount) -- 添加充值金额
			end
			statisticsHelper:rechargeSuccess(GoodsCount,num,itemId,orderId,amount)

			local payment=result.data.payment
			if payment.itemId == "ss_tk_gold_101" then
				base.dylbSucess=1
				-- eventDispatcher:dispatchEvent("acSubscribeDialog_refreshData")
			end
		end
		--使用返利卡后刷新背包数据
		if result.data.bag ~= nil and result.data.bag.info ~= nil then
			---更新背包
	        bagVoApi:clear()
	        local bSlot=result.data.bag.info
	        for k,v in pairs(bSlot) do
	            local itemId=tonumber(RemoveFirstChar(k))
	            bagVoApi:addBag(itemId,v)
	        end
			eventDispatcher:dispatchEvent("prop.dialog.useProp",{})
		end
		if result.data.reward ~= nil then
			local award=FormatItem(result.data.reward) or {}
            G_showRewardTip(award, true)
        end
	elseif result.ret==-126 then
		if global.rechargeFailedNoticed==false then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("buyGoldFailure"),nil,20)
			global.rechargeFailedNoticed=true
		end
	elseif result.ret==-9001 or result.ret==-9002 then
		base:reSetSendPayParms()
	end
end

--显示等待队列已满, 加速或者去升级vip的提示
--param type: 1为建筑 2为生产坦克 3为改装坦克 4为科技研究 5为道具生产 6为出战部队
--param speedCallback: 加速完成之后的回调
--param data: 一些队列需要传参数进来
function vipVoApi:showQueueFullDialog(type,layerNum,speedCallback,data)
	require "luascript/script/game/scene/gamedialog/vip/vipQueueDialog"
	local vd = vipQueueDialog:new(type)
	vd:init(layerNum,speedCallback,data)
	return vd
end

function vipVoApi:setVipFlag(flag)
	self.vipFlag=flag
end

function vipVoApi:getVipFlag()
	return self.vipFlag
end

function vipVoApi:setVipReward(reward)
	self.vipReward = reward or {}
	local sortFunc = function(a, b) return a.sortID < b.sortID end
	table.sort(self.vipReward, sortFunc)
end
function vipVoApi:getVipCfgByVip(vip)
	local cfg = {}
	for k,v in pairs(self.vipReward) do
		if v and tonumber(v.vip) == tonumber(vip) then
			table.insert(cfg, v)
		end
	end
	local sortFunc = function(a, b) return a.sortID < b.sortID end
	table.sort(cfg, sortFunc)
	return cfg
end
-- function vipVoApi:getVipReward(idx)
-- 	return self.vipReward[idx].reward
-- end

-- function vipVoApi:getVipContent(idx)
-- 	return self.vipReward[idx].contect
-- end

function vipVoApi:checkIfHasCanGet()
	if base.heroSwitch==1 and base.vipshop==1 then
		local vipLevel=playerVoApi:getVipLevel()
	    local vf = self:getVf()
	    local subNum = SizeOfTable(vf)
	    local vipNum=playerVoApi:getMaxLvByKey("maxVip")+1
	    local showNum = 0
	    if vipLevel+1>(vipNum-1) then
	      showNum = vipLevel*2+2-subNum
	    elseif vipLevel+2>(vipNum-1) then
	       showNum = (vipLevel+1)*2+2-subNum
	    else
	       showNum = (vipLevel+2)*2+2-subNum
	    end

	    for i=1,showNum do
	    	if self:getVip(i)<= vipLevel and self:getPrice(i) == 0 then
	    		return true
	    	end
	    end
	end
	return false
end


function vipVoApi:setRealReward(id)
	for k,v in pairs(self.vipReward) do
		local unRemoveTb = {{1,12},{2,13},{3,14},{4,15},{5,16},{6,17},{7,18},{8,19},{9,20},{10,21},{11,22},{12,28},{13,29},{14,30},{15,31},{16,32},{17,35},{18,36}}
		local num = 0
		local tbnum = SizeOfTable(unRemoveTb)
		if v.id == id then
			for kk,vv in pairs(unRemoveTb) do
				if id == vv[2] then
					if base.dailyvipOpen == 1 then
						table.insert(self.haveLiBaoflagTb,{vv[1],true})
					else
						table.remove(self.vipReward,k)
					end
				else
					num = num+1
				end
				if num == tbnum then
					table.remove(self.vipReward,k)
				end
			end
		end
	end
	local sortFunc = function(a, b) return a.sortID < b.sortID end
	table.sort(self.vipReward, sortFunc)
end

function vipVoApi:setVf(vf)
	self.vf = vf
end

function vipVoApi:getVf(vf)
	if self.vf==nil then
	  self.vf={}
	end
	return self.vf
end

function vipVoApi:InsertVf(id)
	table.insert(self.vf,id)
end

function vipVoApi:getVip(idx)
	return self.vipReward[idx].vip
end

function vipVoApi:getPrice(idx)
	return self.vipReward[idx].price
end

function vipVoApi:getRealPrice(idx)
	return self.vipReward[idx].realPrice
end

function vipVoApi:getId(idx)
	return self.vipReward[idx].id
end

function vipVoApi:getOtherRechargeCfg(index)
	if index==nil then
		index=1
	end
	local cfg = {
["9009002"]={
	{
		productID={"9","8","7","6","5","4","3","2","1","0"},
		money={"2000","1500","1000","500","300","200","170","140","70","50"},
		showMoney={"2000","1500","1000","500","300","200","170","140","70","50"},
		moneyType="RUB",
		gold={"2740","2020","1320","630","370","240","205","170","85","60"},
	},
	
},
["9009005"]={
	{
		productID={"9","8","7","6","5","4","3","2","1","0"},
		money={"2000","1500","1000","500","300","200","170","140","70","50"},
		showMoney={"2000","1500","1000","500","300","200","170","140","70","50"},
		moneyType="RUB",
		gold={"2740","2020","1320","630","370","240","205","170","85","60"},
	},
},
["0"]={
	{
		productID={"6","5","4","3","2","1"},
		money={"500000","100000","50000","25000","10000","5000"},
		showMoney={"550000","110000","55000","27500","11000","5500"},
		moneyType="IDR",
		gold={"2940","560","280","140","56","28"},
	},
	{
		productID={"5","4","3","2","1"},
		money={"500000","100000","50000","20000","10000"},
        showMoney={"500000","100000","50000","20000","10000"},
		moneyType="IDR",
		gold={"2940","560","280","112","56"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
},
["9014002"]={
	{
		productID={"6","5","4","3","2","1"},
		money={"500000","100000","50000","25000","10000","5000"},
		showMoney={"550000","110000","55000","27500","11000","5500"},
		moneyType="IDR",
		gold={"2940","560","280","140","56","28"},
	},
	{
		productID={"5","4","3","2","1"},
		money={"500000","100000","50000","20000","10000"},
        showMoney={"500000","100000","50000","20000","10000"},
		moneyType="IDR",
		gold={"2940","560","280","112","56"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
},
["9014005"]={
	{
		productID={"6","5","4","3","2","1"},
		money={"500000","100000","50000","25000","10000","5000"},
		showMoney={"550000","110000","55000","27500","11000","5500"},
		moneyType="IDR",
		gold={"2940","560","280","140","56","28"},
	},
	{
		productID={"5","4","3","2","1"},
		money={"500000","100000","50000","20000","10000"},
        showMoney={"500000","100000","50000","20000","10000"},
		moneyType="IDR",
		gold={"2940","560","280","112","56"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
	{
		productID={"6","5","4","3","2","1"},
		money={"5000000","3000000","1000000","500000","200000","50000"},
		showMoney={"5000000","3000000","1000000","500000","200000","50000"},
		moneyType="IDR",
		gold={"30520","17980","5950","2940","1160","280"},
	},
},
	
}

return cfg[G_curPlatName()][index]
end
function vipVoApi:getBindProductIDCfg()
    local cfg={
        Super201OfFleet8400="8400钻石1",
        Super202OfFleet8400="8400钻石2",
        Super203OfFleet8400="8400钻石3",
        Super204OfFleet8400="8400钻石4",
        Super205OfFleet8400="8400钻石5",
        Super206OfFleet8400="8400钻石6",
        Super207OfFleet8400="8400钻石7",
        Super208OfFleet8400="8400钻石8",
        Super209OfFleet8400="8400钻石9",
        Super210OfFleet8400="8400钻石10",
        Super211OfFleet8400="8400钻石11",
        Super212OfFleet8400="8400钻石12",
        Super213OfFleet8400="8400钻石13",
        Super214OfFleet8400="8400钻石14",
        Super215OfFleet8400="8400钻石15",
        Super216OfFleet8400="8400钻石16",
        Super217OfFleet8400="8400钻石17",
        Super218OfFleet8400="8400钻石18",
        Super219OfFleet8400="8400钻石19",
        Super220OfFleet8400="8400钻石20",
        Super221OfFleet8400="8400钻石21",
        Super222OfFleet8400="8400钻石22",
        Super223OfFleet8400="8400钻石23",
        Super224OfFleet8400="8400钻石24",
        Super225OfFleet8400="8400钻石25",
        Super226OfFleet8400="8400钻石26",
        Super227OfFleet8400="8400钻石27",
        Super228OfFleet8400="8400钻石28",
        Super229OfFleet8400="8400钻石29",
        Super230OfFleet8400="8400钻石30",
        Super231OfFleet8400="8400钻石31",
        Super232OfFleet8400="8400钻石32",
        Super233OfFleet8400="8400钻石33",
        Super234OfFleet8400="8400钻石34",
        Super235OfFleet8400="8400钻石35",
        Super236OfFleet8400="8400钻石36",
        Super237OfFleet8400="8400钻石37",
        Super238OfFleet8400="8400钻石38",
        Super239OfFleet8400="8400钻石39",
        Super240OfFleet8400="8400钻石40",
        Super241OfFleet8400="8400钻石41",
        Super242OfFleet8400="8400钻石42",
        Super243OfFleet8400="8400钻石43",
        Super244OfFleet8400="8400钻石44",
        Super245OfFleet8400="8400钻石45",
        Super246OfFleet8400="8400钻石46",
        Super247OfFleet8400="8400钻石47",
        Super248OfFleet8400="8400钻石48",
        Super249OfFleet8400="8400钻石49",
        Super250OfFleet8400="8400钻石50",
        Super251OfFleet8400="8400钻石51",
        Super252OfFleet8400="8400钻石52",
        Super253OfFleet8400="8400钻石53",
        Super254OfFleet8400="8400钻石54",
        Super255OfFleet8400="8400钻石55",
        Super256OfFleet8400="8400钻石56",
        Super257OfFleet8400="8400钻石57",
        Super258OfFleet8400="8400钻石58",
        Super259OfFleet8400="8400钻石59",
        Super260OfFleet8400="8400钻石60",
    }
    return cfg
end
--[[
function vipVoApi:getProductName(productID)
    local cfg={}
    cfg=self:getBindProductIDCfg
    local productName=""
    if cfg[productID] ~=nil then
        productName=cfg[productID]
    end
    return productName
end
--]]

function vipVoApi:getAllRechargeCfg()
    local rechargeTb={}

	local curPlatformName = G_curPlatName()
	if base.isPayOpen==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
		do return end
	end

	local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
	if tmpStoreCfg==nil then
		tmpStoreCfg=localCfg
	end
	local sortCfg=playerCfg.recharge.indexSort

	for k,v in pairs(sortCfg) do
		if v then
			local  index = k
			local temp = {}
			local ext1=""
		    local itemStr=""
		    local itemId=itemStr..sortCfg[index]
		    if platCfg.platPaymentItemID[curPlatformName]~= nil then
		        if type(platCfg.platPaymentItemID[curPlatformName])=="table" then
		            if curPlatformName=="9007002" or G_curPlatName()=="9007012" or curPlatformName=="9009002" or curPlatformName=="9009005" or curPlatformName=="9011001" or curPlatformName=="9011003" or curPlatformName=="9011004" or curPlatformName=="9011005" or G_curPlatName()=="9011006"  or curPlatformName=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" or curPlatformName=="9013002" or curPlatformName=="9014002"  or curPlatformName=="9014005" then
		                itemId=platCfg.platPaymentItemID[G_curPlatName()][tonumber(index)]
		            else
		                local thetmpTb={}
		                thetmpTb["action"]="getChannel"
		                local thecjson=G_Json.encode(thetmpTb)
		                local thechannelid = G_accessCPlusFunction(thecjson)
		                local channelID
		                if thechannelid~=nil and thechannelid~="" then
		                    if string.find(thechannelid,"_") ~=nil then
		                        channelID=Split(thechannelid,"_")[1]
		                    else
		                        channelID=thechannelid
		                    end
		                end
		                if channelID and platCfg.platPaymentItemID[curPlatformName][channelID]~=nil then
		                    itemId=platCfg.platPaymentItemID[curPlatformName][channelID][tonumber(index)]
		                else
		                    itemId=itemStr..sortCfg[index]
		                end
		            end
		        elseif type(platCfg.platPaymentItemID[curPlatformName])=="string" then
		            itemStr=platCfg.platPaymentItemID[curPlatformName]
		            itemId=itemStr..sortCfg[index]
		        end
		    end
			local itemDesc=getlocal(itemId.."_desc")
			local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(index)]
		    
		    local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
			if platLanTb~=nil then
				local payCfg=G_getPayCfg("platCfgStoreCfg")
				itemDesc=getlocal("daily_award_tip_3",{payCfg["gold"][index]})
			end
			local theGoldNum=tmpStoreCfg["gold"][index]
			ext2 = theGoldNum
		    local payPluginId=""
		    local isAndroidPay=base.isAndroidPay
		    if base.isAndroidPay and tonumber(base.isAndroidPay)>0 then
		        if platCfg.platCfgPayPluginId and platCfg.platCfgPayPluginId[G_curPlatName()] and platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)] then
		            payPluginId=platCfg.platCfgPayPluginId[G_curPlatName()][tonumber(base.isAndroidPay)]
		        end
		    end
			if specialFlag==1 then  --俄罗斯安卓第三方支付按钮
		        ext1 = "1"
		    elseif specialFlag==2 then
		        ext1 = "2"
			end
			local currency=GetMoneyName()

			--[[
			productId	商品ID	String	唯一商品编号(游戏道具的ID)	不可空	premium 
			itemType	物品种类	String	游戏内道具种类:消耗类道具为inapp,订阅道具（如：包月）值为subs	不可空	inapp
			price	商品单价	String	商品单价精确到小数点后两位	不可空	0.01
			priceAmountMicros	百万倍的价格金额	long	Price*1000000	不可空	10000
			currencyCode	交易币种	String	货币的种类	不可空	USD
			productName	商品名称	String	商品名称	不可空	Asd
			description	商品描述	String	商品描述	不可空	Asd--]]
			local priceAmountMicros = tostring(tonumber(mPrice)*1000000)
        temp={productId=itemId,itemType="inapp",price=mPrice,priceAmountMicros=priceAmountMicros,currencyCode=currency,productName=itemDesc,description=itemDesc}

            table.insert(rechargeTb,temp)
		end
	end

    
    return rechargeTb

end

---------------------------------vip每日礼包------------------------------------

function vipVoApi:vipDailyRewardCfg()
	if(self.vipVo~=nil)then
		require "luascript/script/config/gameconfig/vipDailyRewardCfg"
		local vipDailyRewardCfg = vipDailyRewardCfg
		return vipDailyRewardCfg
	end
	return {}
end

--每日领取限制(现有配置全为1 ，后端没有设置判断字段，所以未用)
function vipVoApi:dailyLimit( ... )
	local vipDailyRewardCfg = self:vipDailyRewardCfg()
	local dailyLimit = 0
	if vipDailyRewardCfg then
		dailyLimit = vipDailyRewardCfg.limit
	end
	return dailyLimit
end

--配置中每日礼包的价值，用于前端展示
function vipVoApi:dailyVipBoxPrice( index )
	local vipDailyRewardCfg = self:vipDailyRewardCfg()
	local price = 0
	if vipDailyRewardCfg and vipDailyRewardCfg[index].price then
		price = vipDailyRewardCfg[index].price
	end
	return price
end

--配置中的每日奖励，用于前端展示
function vipVoApi:vipDailyReward( page )
	local vipDailyRewardCfg = self:vipDailyRewardCfg()
	local vipDailyRewardTb = {}
	if vipDailyRewardCfg then
		for k,v in pairs(vipDailyRewardCfg) do
			if v.index == page then
				vipDailyRewardTb = vipDailyRewardCfg[page].r
			end
		end
	end
	return vipDailyRewardTb
end

--配置中的每日奖励的vip等级，用于前端展示
function vipVoApi:vipDailyLevelVIP( page )
	local vipDailyRewardCfg = self:vipDailyRewardCfg()
	local vipLevel = 0
	if vipDailyRewardCfg then
		for k,v in pairs(vipDailyRewardCfg) do
			if v.index == page then
				vipLevel = vipDailyRewardCfg[page].vip
			end
		end
	end
	return vipLevel
end

--后端返回的每日奖励领取情况
function vipVoApi:setVipDailyReceiveTb(tb)
	self.vipDailyReceiveTb = tb
end

--后端数据
function vipVoApi:getVipDailyReceiveTb( ... )
	if self.vipDailyReceiveTb then
		return self.vipDailyReceiveTb
	end
	return {}
end

--判断每日Vip礼包有没有领取过，0--可领取 ，1--已领取，2--不可领取 ，3--未知状态
function vipVoApi:haveReceiveDailyVip( vip )
	local num = 0
	local totalNum = playerVoApi:getMaxLvByKey("maxVip")+1
	local vipDailyReceiveTb = self:getVipDailyReceiveTb()
	if vipDailyReceiveTb and SizeOfTable(vipDailyReceiveTb)~=0 then
		local tb = self.vipDailyReceiveTb.v
		for k,v in pairs(tb) do
			if v[1]==vip then
				if v[2]==0 then
					return 0
				elseif v[2]==1 then
					return 1
				end
			else
				num = num+1
			end
		end
		if num == totalNum then
			return 2
		end
	end
	return 3
end

function vipVoApi:vipDailyCanReward( ... )
	local dailyData = self:getDailyVdata()
	if dailyData[2] > dailyData[3] then
		return true
	end
	local vipNum = playerVoApi:getMaxLvByKey("maxVip")
	for i=0,vipNum do
		local state = self:haveReceiveDailyVip( i )
		if state == 0 then
			return true
		end
	end
	return false
end

function vipVoApi:socketHelperVipDaily(callback, vip )
	local function callbackFun(fn,data)
	      local ret,sData=base:checkServerData(data)
	      if ret==true then
	        if sData and sData.data and sData.data.userinfo and sData.data.userinfo.flags and sData.data.userinfo.flags.dvip then
	        	self:setVipDailyReceiveTb(sData.data.userinfo.flags.dvip)
	        end
	        callback()              
	      end            
    end
    socketHelper:vipDailyReward(callbackFun,vip)
end

--标记第二个位置的超级礼包有没有领取
function vipVoApi:setLiBaoFlag( i ,flag)
	local num = 0
	if i then
		if self.haveLiBaoflagTb~=nil then
			for k,v in pairs(self.haveLiBaoflagTb) do
				if v[1] == i then
					v[2]=flag
				else
					num = num +1
				end
				if num == SizeOfTable(self.haveLiBaoflagTb) then
					table.insert(self.haveLiBaoflagTb,{i,flag})
				end
			end
		end
	end
end

--判断之前的第二个礼包有没有领取过，领取过为true
function vipVoApi:getlibaoFlag( i )
	if self.haveLiBaoflagTb then
		for k,v in pairs(self.haveLiBaoflagTb) do
			if v[1]==i then
				return v[2]
			end
		end
	end
	return false
end

--跨天刷新
function vipVoApi:refreshVipDailyData(getNewData)
	local vipLevel = playerVoApi:getVipLevel()
	self.vipDailyReceiveTb.v = {{vipLevel,0}}
	if getNewData then
		getNewData()
	end
end

--VIP等级升级刷新
function vipVoApi:refreshVipDailyDataUpLevel(refreshfun,lastVipLevel)
	local vipLevel = playerVoApi:getVipLevel()
	local vipDailyReceiveTb = self:getVipDailyReceiveTb()
	if vipDailyReceiveTb and vipDailyReceiveTb.v then
		for i=lastVipLevel+1,vipLevel do
			local num = 0
			for k,v in pairs(vipDailyReceiveTb.v) do
				if v[1] ~= i then
					num = num +1
				end
			end
			if num == SizeOfTable(vipDailyReceiveTb.v) then
				table.insert(vipDailyReceiveTb.v,{i,0})
			end
		end
		self.vipDailyReceiveTb.v = vipDailyReceiveTb.v
	end
	if refreshfun then
		refreshfun()
	end
end

--每日VIP点数领取 获取数据
function vipVoApi:getDailyVInfo(data)
	self.dailyData = data
end

function vipVoApi:getDailyVdata()
	if self.dailyData ~= nil then
		return self.dailyData
	end
	return {0,1,1}
end

function vipVoApi:zcRefresh(callBack)
	self.dailyData[1] = self.dailyData[1] + 24*60*60
	self.dailyData[2] = self.dailyData[2] + 1
	eventDispatcher:dispatchEvent("vipYh.point.refresh")
	if callBack then
		callBack()
	end
end

function vipVoApi:clear()
	self.vipVo=nil
	self.vipFlag=false
	self.vipReward=nil
	self.openDialog = nil
	self.payFun=nil
	self.vipDailyReceiveTb=nil
	self.haveLiBaoflagTb = {}
	self.dailyData=nil
end

function vipVoApi:gotoRecharge_forZeroPay(idx, productName2,getCfg)
	local payCfg={ 
					{},
					{},
					{},
					{},
					{},
					{},
					{itemId4="com.cjjdhonor.01", itemId3="com.cjjdhw.01", itemId2="3870", itemId="com.cjjd.lbl01", gold=0, rmb=1},
					{itemId4="com.cjjdhonor.06", itemId3="com.cjjdhw.06", itemId2="3871", itemId="com.cjjd.lbl06", gold=0, rmb=6},
					{itemId4="com.cjjdhonor.012", itemId3="com.cjjdhw.012", itemId2="3872", itemId="com.cjjd.lbl12", gold=105, rmb=12},
					{itemId4="com.cjjdhonor.12", itemId3="com.cjjdhw.12", itemId2="3873", itemId="com.cjjd.lbl012", gold=0, rmb=12},
					{itemId4="com.cjjdhonor.30", itemId3="com.cjjdhw.30", itemId2="3874", itemId="com.cjjd.lbl30", gold=0, rmb=30},
					{itemId4="com.cjjdhonor.068", itemId3="com.cjjdhw.068", itemId2="3875", itemId="com.cjjd.lbl68", gold=625, rmb=68},
					{itemId4="com.cjjdhonor.68", itemId3="com.cjjdhw.68", itemId2="3861", itemId="com.cjjd.lb68", gold=0, rmb=68},
					{itemId4="com.cjjdhonor.98", itemId3="com.cjjdhw.98", itemId2="3862", itemId="com.cjjd.lb98", gold=0, rmb=98},
					{itemId4="com.cjjdhonor.0128", itemId3="com.cjjdhw.0128", itemId2="3876", itemId="com.cjjd.lbl128", gold=1200, rmb=128}, 
					{itemId4="com.cjjdhonor.128", itemId3="com.cjjdhw.128", itemId2="3863", itemId="com.cjjd.lb128", gold=0, rmb=128}, 
					{itemId4="com.cjjdhonor.198", itemId3="com.cjjdhw.198", itemId2="3864", itemId="com.cjjd.lb198", gold=0, rmb=198}, 
					{itemId4="com.cjjdhonor.0228", itemId3="com.cjjdhw.0228", itemId2="3878", itemId="com.cjjd.lbl228", gold=2280, rmb=228}, 
					{itemId4="com.cjjdhonor.228", itemId3="com.cjjdhw.228", itemId2="3877", itemId="com.cjjd.lbl0228", gold=0, rmb=228}, 
					{itemId4="com.cjjdhonor.328", itemId3="com.cjjdhw.328", itemId2="3865", itemId="com.cjjd.lb328", gold=0, rmb=328}, 
					{itemId4="com.cjjdhonor.648", itemId3="com.cjjdhw.648", itemId2="3866", itemId="com.cjjd.lb648", gold=0, rmb=648}, 

					{itemId4="com.cjjd.003", itemId3="com.cjjd.003", itemId2="3890", itemId="com.cjjd.003", gold=25, rmb=3}, 
					{itemId4="com.cjjd.03", itemId3="com.cjjd.03", itemId2="3891", itemId="com.cjjd.03", gold=0, rmb=3}, 
					{itemId4="com.cjjd.018", itemId3="com.cjjd.018", itemId2="3892", itemId="com.cjjd.018", gold=160, rmb=18}, 
					{itemId4="com.cjjd.18", itemId3="com.cjjd.18", itemId2="3893", itemId="com.cjjd.18", gold=0, rmb=18}, 
					{itemId4="com.cjjd.036", itemId3="com.cjjd.036", itemId2="3894", itemId="com.cjjd.036", gold=325, rmb=36}, 
					{itemId4="com.cjjd.36", itemId3="com.cjjd.36", itemId2="3895", itemId="com.cjjd.36", gold=0, rmb=36}, 
					{itemId4="com.cjjd.060", itemId3="com.cjjd.060", itemId2="3896", itemId="com.cjjd.060", gold=550, rmb=60}, 
					{itemId4="com.cjjd.60", itemId3="com.cjjd.60", itemId2="3897", itemId="com.cjjd.60", gold=0, rmb=60}, 
					{itemId4="com.cjjd.00288", itemId3="com.cjjd.00288", itemId2="3898", itemId="com.cjjd.00288", gold=2980, rmb=288}, 
					{itemId4="com.cjjd.288", itemId3="com.cjjd.288", itemId2="3899", itemId="com.cjjd.288", gold=0, rmb=288}, 
				 }

    if getCfg and getCfg == true then
		return payCfg
	end

    if payCfg[idx]==nil then
    	return
    end

    local payCfg=payCfg[idx]
    local moneyNum=payCfg.rmb
    local itemId=payCfg.itemId
    local parmTb={mPrice=moneyNum,addgold=payCfg.gold,itemId=itemId,productName=productName2}

	print("-------------------------------充值")
	G_dayin(parmTb)
    if base.isPayOpen==0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
        do return end
    end

    global.rechargeFailedNoticed=false --如果充值失败了是否要弹出失败面板 false:弹出  true:不弹
    
    if PlatformManage~=nil then --判断是否存在PlatformManage类
    	local curZoneid=tostring(base.curZoneID)
            
        if G_is3KwanPlat()==true or G_curPlatName()=="9004032" then
            if(base.curOldZoneID and tonumber(base.curOldZoneID)>0 and base.curOldZoneID~=base.curZoneID)then
                curZoneid = tostring(base.curOldZoneID);
            end
        end
        if G_isIOS() then
            print("ios common buy start");
            local productName=getlocal(parmTb.productName)
            local mPrice=parmTb.mPrice--现金
            local addgold=parmTb.addgold--游戏钻石
            local itemId=parmTb.itemId
            
            local tmpTb={}
            tmpTb["action"]="buyItemByTypeForIOS"
            tmpTb["parms"]={}
            tmpTb["parms"]["itemIndex"]=""--德国没有用
            tmpTb["parms"]["itemid"]=itemId
            tmpTb["parms"]["name"]=tostring(productName)
            tmpTb["parms"]["desc"]=""
            tmpTb["parms"]["price"]=mPrice
            tmpTb["parms"]["count"]=1
            tmpTb["parms"]["pic"]=""
            tmpTb["parms"]["zoneid"]=curZoneid
            tmpTb["parms"]["currency"]=GetMoneyName()
            tmpTb["parms"]["ext1"]=itemId
            tmpTb["parms"]["ext2"]=""
            tmpTb["parms"]["ext3"]=""
            tmpTb["parms"]["addgold"]=tostring(addgold)
            tmpTb["parms"]["paymentFlag"]=tostring(base.isPay1Open)--日本支付方式修改
            local itemlist={}
            tmpTb["parms"]["platitemlist"]=G_Json.encode(itemlist)

            local cjson=G_Json.encode(tmpTb)
            deviceHelper:luaPrint("ios common buy parms:"..cjson);
            G_accessCPlusFunction(cjson)
            print("ios common buy end")
        else
        	local function nilFunc()
        	end
            local ext1=""
            local itemId=itemId
            local itemDesc=getlocal(parmTb.productName)
            local mPrice=parmTb.mPrice
            local ext2 = parmTb.addgold
            local payPluginId=""
            local curZoneid=curZoneid
            local currency=GetMoneyName()
    		local curPlatformName = G_curPlatName()

            -- 合作方说之前旧档位的ios和应用包等渠道的映射都不要了，只有联想渠道做映射
            if platCfg.platPaymentItemID[curPlatformName]~= nil then
            	if type(platCfg.platPaymentItemID[curPlatformName])=="table" then
			        local thetmpTb={}
			        thetmpTb["action"]="getChannel"
			        local thecjson=G_Json.encode(thetmpTb)
			        local thechannelid = G_accessCPlusFunction(thecjson)
			        local channelID
			        if thechannelid~=nil and thechannelid~="" then
			            if string.find(thechannelid,"_") ~=nil then
			                channelID=Split(thechannelid,"_")[1]
			            else
			                channelID=thechannelid
			            end
			        end
			        
			        -- 新档位逻辑不同于旧档位，现在只有联想要特殊处理
			        if channelID and curPlatformName=="9003001" and platCfg.platPaymentItemID[curPlatformName][channelID]~=nil then
			        	if channelID=="15" then
				            itemId=payCfg.itemId2
				        elseif channelID=="8" or channelID=="271" then
				            itemId=payCfg.itemId3
						elseif channelID=="265" then
							itemId=payCfg.itemId4
				        end
			        end

			        if curPlatformName=="9003001" and tonumber(ext2)==0 and (channelID=="71" or channelID=="86") then
			        	ext2 = 1
			        end
			    end
				-- 9001007是3k的华为子渠道（鸿蒙系统），使用的是联运的母包，所以itemId得用联运的华为key
				if curPlatformName=="9001007" then
					itemId=payCfg.itemId3
				end
			end
            AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,payPluginId,curZoneid,ext1,ext2);
        end
    end
end

------------------- vip扩展 -------------------
function vipVoApi:getSVIPCfg(key)
	require "luascript/script/config/gameconfig/svipCfg"
	if key then
		return svipCfg[key]
	else
		return svipCfg
	end
end

-- vip15 抽奖
function vipVoApi:showSVIPDrawDialog(layerNum)
	-- 等级限制
	local limitLv = self:getSVIPCfg("levelLimit")
	if limitLv > playerVoApi:getPlayerLevel() then
		G_showTipsDialog(getlocal("newUI_speed_lb7", {limitLv}))
		do return end
	end
	require "luascript/script/game/scene/gamedialog/vipDialog/vipDrawDialog"
	local openDialog=vipDrawDialog:new()
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- vip点抽奖
function vipVoApi:draw(drawNum, callFunc)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callFunc then
				callFunc(sData.data)
			end
		end
	end
	socketHelper:svip_draw(drawNum, requestCallBack)
end

-- 红钻数量
function vipVoApi:getVipPropCount(itemKey)
	return base.vipPropInfo[itemKey] or 0
end

function vipVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."vipDraw_jump"
	
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function vipVoApi:setJumpFlag(flag)
	local flagValue = flag
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = zoneId.."@"..uid.."@".."vipDraw_jump"

	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
	CCUserDefault:sharedUserDefault():flush()
end