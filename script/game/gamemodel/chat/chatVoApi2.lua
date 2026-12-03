chatVoApi2={
	msgluckybg1={},
	msgluckybg2={}
}

function chatVoApi2:clear()
    
end

function chatVoApi2:refreshluckybag(idx)
	if idx==1 then
		self.msgluckybg1 = {}
	else
		self.msgluckybg2 = {}
	end
end

function chatVoApi2:getLuckyBagBg(idx)
	if idx==1 then
		return self.msgluckybg1
	else
		return self.msgluckybg2
	end
end

--点击了cell或cell上某个按钮 type 1:用户信息,2:战报,3:军团战战报，5:远征战报; 100 装备信息; 13叛军(海盗)坐标，可以跳转地图,101将领试炼任务ID
function chatVoApi2:cellClick(idx, type, ixs, that)
    PlayEffect(audioCfg.mouseClick)
	local chatVo=chatVoApi:getChatVoByIndex(idx,ixs)

	local isUserSelf = false -- 是否是当前玩家发送的消息

	if chatVo and chatVo.type<=3 then
		if tostring(chatVo.sender)==tostring(playerVoApi:getUid())  then
			isUserSelf = true
		end
		if type==1 then
			local function emailCallBack()
				if tostring(chatVo.sender)==tostring(playerVoApi:getUid()) then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_message_info_tip1"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("player_message_info_tip1"),true,that.layerNum+2)
					return false
				else
					local lyNum=that.layerNum+2
                    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
			        local td=emailDetailDialog:new(lyNum,nil,nil,chatVo.senderName,nil,nil,nil,nil,chatVo.sender)
			        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,that.layerNum+2)
			        sceneGame:addChild(dialog,lyNum)
					return true
				end
				--that.editMsgBox:setVisible(false)
			end
			local function whisperCallBack()
				if tostring(chatVo.sender)==tostring(playerVoApi:getUid()) then
					--smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("player_message_info_tip2"),30)
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("message_scene_whiper_prompt"),true,that.layerNum+2)
					return false
				else
					local senderName=chatVo.senderName
					if that.chatDialog then
						that.chatDialog:changeReciver(senderName,chatVo.sender)
					end
					return true
				end
				--that.editMsgBox:setVisible(false)
			end
			local function 	resetBoxCallBack()
			end
			local function 	addBlackList()
				local uid=chatVo.sender
				local name=chatVo.senderName
				local blackList=G_getBlackList()
				if blackList and SizeOfTable(blackList)>0 then
					for k,v in pairs(blackList) do
						if tonumber(uid)==tonumber(v.uid) and tostring(name)==tostring(v.name) then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{name}),28)
							do return end
						end
					end
				end
				if SizeOfTable(G_getBlackList())>=G_blackListNum then
			         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("blackListMax"),28)
			        do return end
			    end
				local function confirmHandler()
					local toBlackTb={uid=uid,name=name}
					local isSuccess=G_saveNameAndUidInBlackList(toBlackTb)
					if isSuccess==true then
						smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shieldSuccess",{name}),28)
					end
				end
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("shieldDesc",{name}),nil,that.layerNum+2)
			end
            local function 	addMailList()
                local uid=chatVo.sender
				local name=chatVo.senderName
				local blackList=G_getMailList()
				if blackList and SizeOfTable(blackList)>0 then
					for k,v in pairs(blackList) do
						if tonumber(uid)==tonumber(v.uid) and tostring(name)==tostring(v.name) then
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{name}),28)
							do return end
						end
					end
				end
				if SizeOfTable(blackList)>=G_mailListNum then
			         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("mailListMax"),28)
			        do return end
			    end
				local function confirmHandler()
					local function callback(fn,data)
		                local ret,sData=base:checkServerData(data)
		                if ret==true then
                            local function callbackList(fn,data)
						          local ret,sData=base:checkServerData(data)
						          if ret==true then
						          end
						     end
                            socketHelper:friendsList(callbackList)
		                	
		                end
		            end
					socketHelper:friendsAdd(name,uid,callback)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("addMailListSuccess",{name}),28)
				end
				smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("mailListDesc",{name}),nil,that.layerNum+2)
            end
			local params=chatVo.params
			local content1=getlocal("player_message_info_name",{chatVo.senderName,params.level,playerVoApi:getRankName(params.rank)})
			local powerStr=string.gsub(params.power, " ", "+")
			local powerNum=FormatNumber(tonumber(powerStr))
			
			local content2=getlocal("player_message_info_power").."    "..powerNum
			--是否有联盟
			if params.allianceName then
				content3=getlocal("player_message_info_alliance").."    "..params.allianceName
			else
				content3=getlocal("player_message_info_alliance").."    "..getlocal("alliance_info_content")
			end
			local content={{content1,G_t5},{content2,G_t5},{content3,G_t5}}
			local pic={params.pic}
			local rank=params.rank
			local serverWarRank=params.wr or 0
			local startTime=params.st or 0
			if chatVo.sender==playerVoApi:getUid() then
			    pic = {playerVoApi:getPic()}
			    local photoBoxAdd = playerVoApi:getPicOther()
			    if photoBoxAdd then
				    for i=1,SizeOfTable(photoBoxAdd) do
				    	pic[i+1] = photoBoxAdd[i]
				    end
				end
				local card, cardCd = playerVoApi:getUsingCard()
				if card then
					pic[5] = {card, cardCd}
				end
				smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_email"),emailCallBack,getlocal("player_message_info_whisper"),whisperCallBack,getlocal("player_message_info_title"),content,nil,that.layerNum+1,1,nil,resetBoxCallBack,nil,pic,nil,nil,nil,nil,rank,serverWarRank,startTime,chatVo.senderName,chatVo.sender)
			else
				if params.pic2 then
					for i=1,SizeOfTable(params.pic2) do
				    	pic[i+1] = params.pic2[i]
				    end
				end
				if params.usingCard then
					pic[5] = {params.usingCard, params.cardCd}
				end
				smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(550,530),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),getlocal("player_message_info_email"),emailCallBack,getlocal("player_message_info_whisper"),whisperCallBack,getlocal("player_message_info_title"),content,nil,that.layerNum+1,1,nil,resetBoxCallBack,nil,pic,getlocal("shield"),addBlackList,getlocal("addFriend"),addMailList,rank,serverWarRank,startTime,chatVo.senderName,chatVo.sender)
			end
		elseif type==2 then
			local params=chatVo.params
			local oldReport,reportId
			if params then
				oldReport=params.report
				reportId=params.reportId
			end
			local function showReportDetail(report)
				local titleStr=""
				if report.type==1 then
					titleStr=getlocal("fight_content_fight_title")
				elseif report.type==2 then
					titleStr=getlocal("scout_content_scout_title")
				elseif report.type==3 then
					titleStr=getlocal("fight_content_return_title")
				end
				local layerNum=that.layerNum+1
                require "luascript/script/game/scene/gamedialog/emailDetailDialog"
				local td=emailDetailDialog:new(layerNum,2,nil,nil,nil,tonumber(chatVo.sender),report)
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,titleStr,false,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
			if oldReport~=nil then
				showReportDetail(oldReport)
			elseif reportId ~= nil then--上面仍然保留，更新一段时间没有问题在删掉
				emailVoApi:getSharedReport(reportId,params.uid,showReportDetail)
			end
		elseif type==3 or type==5 then
			local params=chatVo.params
			local oldReport,reportId
			if params then
				oldReport=params.report
				reportId=params.reportId
			end
			local function gotoBattle(report)
				local data={data={report=report},isAttacker=params.isAttacker,isReport=true}
				if type==3 then
					data.isInAllianceWar=true
				end
	            battleScene:initData(data)
			end
			if oldReport~=nil then
				gotoBattle(oldReport)
			elseif reportId ~= nil then--上面仍然保留，更新一段时间没有问题在删掉
				local function callback(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true then
						if sData and sData.data and sData.data.content then
							local report = sData.data.content.report
							if report then
								gotoBattle(report)
							end
						end
					end
				end
				socketHelper:readSharedMilitaryReport(reportId,params.uid,callback) 
	        end
	    elseif type==4 then
			local params=chatVo.params
			local redid=params.paramTab.redid
			-- print("that.redid: ", redid)
	        if redid > 0 then
	            local vrd=acGrabRedGrabDialog:new()
	            local vd = vrd:init(that.layerNum + 1, redid)
	        end
	    elseif type==6 then
	    	local params=chatVo.params
			local report
			if params then
				report=params.report
			end
			if report~=nil and SizeOfTable(report)>0 then
				local layerNum=that.layerNum+1
		        local td=sertverWarReportDetailDialog:new(layerNum,report,true)
		        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_report_title"),false,layerNum)
		        sceneGame:addChild(dialog,layerNum)
			end
		elseif type==7 then
	        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
	        if buildVo and buildVo.level<4 then --指挥中心5级开放军团
	            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
	            do return end
	        end

			local params=chatVo.params
			local aid=params.paramTab.aid
			-- print("that.aid: ", aid)
	        if aid and aid > 0 then
	            local function showInfoHandler(allianceVo)
					if allianceVo then
						local function applyHandle(operationType)
							if operationType==1 then 		--申请
								if allianceVo.type==1 then 	--1 是需要审批，0 是直接加入
									allianceVoApi:setNeedFlag(nil,1)
								end
							elseif operationType==2 then 	--取消申请
								allianceVoApi:setNeedFlag(nil,1)
							end
						end
						require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
		                if base.allianceFlagSwitch==1 and allianceVo.allianceFlag and SizeOfTable(allianceVo.allianceFlag)==SizeOfTable(allianceFlagCfg.list) then
		                	allianceSmallDialog:allianceInforDialogNewForFlag("PanelHeaderPopup.png",CCSizeMake(550,830),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,that.layerNum + 1,allianceVo,applyHandle)
		                else 
			                allianceSmallDialog:allianceInforDialog("PanelHeaderPopup.png",CCSizeMake(550,830),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,that.layerNum + 1,allianceVo,applyHandle)
						end
					end
				end
				local allianceVo = allianceVoApi:getAllianceByAid(aid)
				if allianceVo then
					showInfoHandler(allianceVo)
				else
                    allianceVoApi:getAllianceFromServerByAid(aid,showInfoHandler)
				end
	        end
		elseif type==8 or type==9 or type==10 or type==11 or type==12 then
			local params=chatVo.params
			local report
			local landform
			if params then
				report=params.report
				if params.landform then
					landform={params.landform,params.landform}
				end
			end
			if report~=nil then
				local battleType=nil
				if type==8 then
					battleType = 1
				elseif type==9 then
					battleType=3
				elseif type==10 then
					battleType=4 
				elseif type==11 then
					battleType=6
				end
				if params.battleType then
					battleType = params.battleType
				end
				local data={data={report=report},landform=landform,isReport=true,battleType=battleType}
	            battleScene:initData(data)
	        end
		elseif type==100 then
			require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
	        local smallDialog=superEquipInfoDialog:new()
	        smallDialog:init(that.layerNum+ 1,chatVo.params.eId,4,nil,nil,chatVo.params.equipVo)
	    elseif type==101 then
	    	local params=chatVo.params
	    	local heroTrial = params.heroTrialData
	    	local function onConfirm()
	    		if heroTrial.et and base.serverTime > heroTrial.et then
	    			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_gameOver"),30)
	    		elseif heroTrial.ownId then
		    		local function onRequestEnd(fn,data)
	                    local ret,sData=base:checkServerData(data)
	                    if ret==true then
	                        if sData and sData.data and sData.data.anneal then
	                        	local annealData = sData.data.anneal
	                            if annealData.stat == 1 and base.serverTime < annealData.expireTs then--todo 后端会返回任务状态（未过期且为完成时前往）
		                            if that.chatDialog and that.chatDialog.close then
										that.chatDialog:close()
									end
							    	if mainUI:changeToWorld()==true then
								    	worldScene:focus(annealData.x,annealData.y)
								    end
								else
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_gameOver"),30)
								end
	                        end
	                    end
	                end
	                socketHelper:heroTrialDataGet(4,heroTrial.ownId,onRequestEnd)  
	            end
	    	end
	    	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("heroTrial_isGoto"),nil,that.layerNum+1)
		elseif type==102 then
			local params=chatVo.params
	    	local weaponVo = params.weapon
	    	local ownName = params.name
			smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,that.layerNum+1,weaponVo,ownName)
		elseif type==103 then
			local params=chatVo.params
	    	local redid = params.redBag
	    	local function showInfoFun(redGiftInfo)
	    		smallDialog:showRedBagDetailDialog(that.layerNum+1,redGiftInfo)
	    		if that.chatDialog.checkCanRefresh and that.chatDialog:checkCanRefresh()==true then
		    		if that.chatDialog and that.chatDialog.refresh then
						that.chatDialog:refresh()
					end
				end
	    	end
	    	playerVoApi:getRedInformation(redid,showInfoFun)
	    elseif type==110 then
    		local params=chatVo.params
	    	local function showInfoFun(data)
				local id = data.id
				local uid = data.sender
				local curPro = data.left
				local maxPro = data.nu
				local name = data.uname
				local goldNum = params.goldNum
				local ulist = data.ulist
				local isDraw = data.received==1

				-- --test==========
				-- local xx1={1,"name",{p={p1=2}},4,5,6}
				-- local ulist = {xx1,xx1,xx1,xx1,xx1,xx1,xx1}--data.ulist
				require "luascript/script/game/scene/gamedialog/activityAndNote/acAlliancesharechatDialog"
				local sd=acAlliancesharechatDialog:new(that.layerNum+1)
				local dialog=sd:init(id,uid,curPro,maxPro,name,goldNum,ulist,isDraw)
				sceneGame:addChild(dialog,that.layerNum+1)
	    	end
			local function realSwitchSubTab(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true and sData.data then
	            	showInfoFun(sData.data.ginfo)
		        end
		    end
		    socketHelper:allianceshare_view(chatVo.params.id,realSwitchSubTab)
		elseif type==111 then
	    	local params=chatVo.params
	    	local function showInfoFun(data)
	    		if(playerVoApi:getUid()==data.sender)then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_share_notice"),30)
				else
					local id = data.id
					local uid = data.sender
					local curPro = data.left
					local maxPro = data.nu
					local name = data.uname
					local goldNum = data.nu
					local ulist = data.ulist
					local isDraw = data.received==1

					-- --test==========
					-- local xx1={1,"name",{p={p1=2}},4,5,6}
					-- local ulist = {xx1,xx1,xx1,xx1,xx1,xx1,xx1}--data.ulist
					require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversary2sharechatDialog"
					local sd=acAnniversary2sharechatDialog:new(that.layerNum+1)
					local dialog=sd:init(id,uid,curPro,maxPro,name,goldNum,ulist,isDraw)
					sceneGame:addChild(dialog,that.layerNum+1)
				end
	    	end
			local function realSwitchSubTab(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true and sData.data then
		        	print_r(sData,"anniversary2_view")
	            	showInfoFun(sData.data.sinfo)
		        end
		    end
		    socketHelper:anniversary2_view(chatVo.params.id,realSwitchSubTab)
		elseif type==112 then
			local params=chatVo.params
			if params.double112019 and params.double112019Ts then
                G_goToDialog("double112019",that.layerNum+1,true)
			else
		    	local function showInfoFun(data)
					local id = data[1]
					local uid = data[2]
					local curPro = data[11]
					local maxPro = data[8]
					local name = data[3]
					local goldNum = params.goldNum
					local ulist = data[7]
					local isDraw = data[12]==true or data[13]==true
					local isFirst= data[13]

					local function sgshopFun()
						require "luascript/script/game/scene/gamedialog/activityAndNote/acSgshopChatDialog"
						local sd=acSgshopChatDialog:new(that.layerNum+1)
						local dialog=sd:init(id,uid,curPro,maxPro,name,goldNum,ulist,isDraw)
						sceneGame:addChild(dialog,that.layerNum+1)
					end

					if true or isFirst==true then
						local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
					    maskBg2:setTouchPriority(-(that.layerNum-1)*20-20)
					    local rect2=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
					    maskBg2:setContentSize(rect2)
					    maskBg2:setOpacity(150)
					    maskBg2:setAnchorPoint(ccp(0,0))
					    maskBg2:setIsSallow(true) -- 点击事件透下去
					    maskBg2:setPosition(ccp(0,0))
					    sceneGame:addChild(maskBg2,that.layerNum)

						CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
						CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
					    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSgshop.plist")
						CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
						CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
						
						local spEff
						local function openFun()
							spEff:stopAllActions()
							spEff:setRotation(0)

					        local dustArr=CCArray:create()
					        local function callfun2()
					        	maskBg2:removeFromParentAndCleanup(true)
					        	maskBg2=nil
								spEff:removeFromParentAndCleanup(true)
								spEff=nil
						    	sgshopFun()
						    end
						    local callBackFun2 = CCCallFunc:create(callfun2)

					        for i=1,16 do
					            local nameStr="sgshope_eff"..i..".png"
					            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
					            dustArr:addObject(frame)
					        end
					        local animation=CCAnimation:createWithSpriteFrames(dustArr)
					        animation:setDelayPerUnit(0.05)
					        local animate=CCAnimate:create(animation)
					        local acArr2=CCArray:create()
					        local delayTime2 = CCDelayTime:create(0.5)
					        acArr2:addObject(animate)
					        acArr2:addObject(delayTime2)
					        acArr2:addObject(callBackFun2)
					        local seq2=CCSequence:create(acArr2)
					        spEff:runAction(seq2)
						end
						spEff=LuaCCSprite:createWithSpriteFrameName("sgshope_eff1.png",openFun)
					    spEff:setTouchPriority(-(that.layerNum-1)*20-22)
				        spEff:setScale(1.5)
				        spEff:setAnchorPoint(ccp(0.5,0.5))
				        spEff:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
				        sceneGame:addChild(spEff,that.layerNum+1)

						local rotateBy1 = CCRotateBy:create(0.2,-30)
		                local rotateBy2 = CCRotateBy:create(0.2,60)
		                local rotateBy3 = CCRotateBy:create(0.2,-60)
		                local rotateBy4 = CCRotateBy:create(0.2,30)
		                local delayTime2 = CCDelayTime:create(0.5)
		                local acArr=CCArray:create()
		                acArr:addObject(rotateBy1)
	                    acArr:addObject(rotateBy2)
	                    acArr:addObject(rotateBy3)
	                    acArr:addObject(rotateBy4)
	                    acArr:addObject(delayTime2)
	                    local seq=CCSequence:create(acArr)
		                spEff:runAction(CCRepeatForever:create(seq))
						-- 
					else
						sgshopFun()
					end
		    	end
				local function realSwitchSubTab(fn,data)
			        local ret,sData=base:checkServerData(data)
			        if ret==true and sData.data then
		            	showInfoFun(sData.data.redbaginfo)
			        end
			    end
			    socketHelper:sgshopPanicBuying(realSwitchSubTab,"grabbag",nil,nil,nil,nil,nil,nil,chatVo.params.id)
			end
		elseif type==115 then
    		local params=chatVo.params
	    	local function showInfoFun(data)
				local id = data[1]
				local uid = data[2]
				local curPro = data[11]
				local maxPro = data[8]
				local name = data[3]
				local goldNum = params.goldNum
				local ulist = data[7]
				local isDraw = data[12]==true or data[13]==true
				local isFirst= data[13]

				local function double112018Fun()
					require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112018ChatDialog"
					local sd=acDouble112018ChatDialog:new(that.layerNum+1)
					local dialog=sd:init(id,uid,curPro,maxPro,name,goldNum,ulist,isDraw)
					sceneGame:addChild(dialog,that.layerNum+1)
				end

				if true or isFirst==true then
					local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
				    maskBg2:setTouchPriority(-(that.layerNum-1)*20-20)
				    local rect2=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
				    maskBg2:setContentSize(rect2)
				    maskBg2:setOpacity(150)
				    maskBg2:setAnchorPoint(ccp(0,0))
				    maskBg2:setIsSallow(true) -- 点击事件透下去
				    maskBg2:setPosition(ccp(0,0))
				    sceneGame:addChild(maskBg2,that.layerNum)

					CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
					CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
				    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSgshop.plist")
					CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
					CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
					
					local spEff
					local function openFun()
						spEff:stopAllActions()
						spEff:setRotation(0)

				        local dustArr=CCArray:create()
				        local function callfun2()
				        	maskBg2:removeFromParentAndCleanup(true)
				        	maskBg2=nil
							spEff:removeFromParentAndCleanup(true)
							spEff=nil
					    	double112018Fun()
					    end
					    local callBackFun2 = CCCallFunc:create(callfun2)

				        for i=1,16 do
				            local nameStr="sgshope_eff"..i..".png"
				            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
				            dustArr:addObject(frame)
				        end
				        local animation=CCAnimation:createWithSpriteFrames(dustArr)
				        animation:setDelayPerUnit(0.05)
				        local animate=CCAnimate:create(animation)
				        local acArr2=CCArray:create()
				        local delayTime2 = CCDelayTime:create(0.5)
				        acArr2:addObject(animate)
				        acArr2:addObject(delayTime2)
				        acArr2:addObject(callBackFun2)
				        local seq2=CCSequence:create(acArr2)
				        spEff:runAction(seq2)
					end
					spEff=LuaCCSprite:createWithSpriteFrameName("sgshope_eff1.png",openFun)
				    spEff:setTouchPriority(-(that.layerNum-1)*20-22)
			        spEff:setScale(1.5)
			        spEff:setAnchorPoint(ccp(0.5,0.5))
			        spEff:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
			        sceneGame:addChild(spEff,that.layerNum+1)

					local rotateBy1 = CCRotateBy:create(0.2,-30)
	                local rotateBy2 = CCRotateBy:create(0.2,60)
	                local rotateBy3 = CCRotateBy:create(0.2,-60)
	                local rotateBy4 = CCRotateBy:create(0.2,30)
	                local delayTime2 = CCDelayTime:create(0.5)
	                local acArr=CCArray:create()
	                acArr:addObject(rotateBy1)
                    acArr:addObject(rotateBy2)
                    acArr:addObject(rotateBy3)
                    acArr:addObject(rotateBy4)
                    acArr:addObject(delayTime2)
                    local seq=CCSequence:create(acArr)
	                spEff:runAction(CCRepeatForever:create(seq))
					-- 
				else
					Double112018Fun()
				end
	    	end
			local function realSwitchSubTab(fn,data)
		        local ret,sData=base:checkServerData(data)
		        if ret==true and sData.data then
	            	showInfoFun(sData.data.redbaginfo)
		        end
		    end
		    socketHelper:double112018PanicBuying(realSwitchSubTab,"grabbag",nil,nil,nil,nil,nil,nil,chatVo.params.id)
		elseif type==13 then
	    	local params=chatVo.params
	    	local rebelInfo=params.rebelInfo
	    	if rebelInfo and rebelInfo.x and rebelInfo.y then
		    	if that.chatDialog and that.chatDialog.close then
					that.chatDialog:close()
				end
		    	if mainUI:changeToWorld()==true then
			    	worldScene:focus(rebelInfo.x,rebelInfo.y)
			    end
		    end
        elseif type==16 then --分享数据处理
			local params=chatVo.params
			if params.report then
				local player={name=params.name,uid=params.uid}
				G_goToShareDialog(player,params.report,that.layerNum+1)
			end
		elseif type==17 then
			local params=chatVo.params
			if params.report and dailyNewsVoApi and dailyNewsVoApi.showDailyNewsDialog then
				dailyNewsVoApi:showDailyNewsDialog(that.layerNum+1,params.report)
			end
		elseif type==18 then
			local params=chatVo.params
			if params and params.paramTab and params.paramTab.functionStr then
				if that.chatDialog and that.chatDialog.close then
					that.chatDialog:close()
				end
				jump_judgment(params.paramTab.functionStr)	
			end
		elseif type==113 then
			local params = chatVo.params
			if params and params.domainWarScout then
				allianceDomainVoApi:showAllianceDomainScoutReportDialog(that.layerNum+1,params.domainWarScout,true,nil,true)
			end
		elseif type==114 then
			local params = chatVo.params
			if params.tenderProp and base.tenderSwitch==1 then
				tenderVoApi:showPropInfoSmallDialog(that.layerNum+1,that,nil,true,params.tenderProp)
			end
		elseif type==116 then
	    	local params=chatVo.params
	    	local pddShareData = params.pddShareData

			local pddVo = activityVoApi:getActivityVo("pdd")
    		if (pddShareData.et and base.serverTime > pddShareData.et) or pddVo==nil or activityVoApi:isStart(pddVo)==false then
    			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_pdd_share_notice"),30)
    		elseif pddShareData.ownId then
	    		local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.page then
                            G_closeAllCommonDialog()

			                activityVoApi:updateAllShowState()
							require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
							mainUI.dialog_acAndNote = activityAndNoteDialog:new()
							local tbArr=nil--{getlocal("activity"),getlocal("mutiplayer_activity_tab"),getlocal("dailyActivity_title"),getlocal("note")
							local vd = mainUI.dialog_acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,3);
							sceneGame:addChild(vd,3);

			                require "luascript/script/game/scene/gamedialog/activityAndNote/acPddDialog"
			                local td = acPddDialog:new()
			                local tabTb = {getlocal("activity_pdd_tab1"),getlocal("activity_pdd_tab2")}
			                local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_pdd_title"),true,4);
			                sceneGame:addChild(vd,4)
			                td:gotoTab2(sData.data.page,sData.data.wz)
						else
							smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_pdd_share_notice"),30)
                        end
                    end
                end
                socketHelper:pdd_getPage(pddShareData.orderId,onRequestEnd)  
            end
        elseif type==118 then--组件芯片
			local params=chatVo.params
	    	local chipId = params.chipId
	    	if chipId and chipId ~= 0 then
	    		tacticalVoApi:showShareChipDetailDialog(that.layerNum+1,chipId)
	    	end
	    elseif type==119 then--战术组件探宝邀请
            local params=chatVo.params
            if playerVoApi:getUid() ~= params.uid then
		    	local taskId = params.tacLotteryId
		    	if taskId and taskId ~= 0 then
		    		tacticalVoApi:showLotteryHelpSDialog(taskId,nil,that.layerNum+1)
		    	end
		    end
    	elseif type==120 then--大洋牛仔
			boatRaceVoApi:showMainDialog(that.layerNum+1)
		elseif type==121 then -- 联合军演邀请
			local function callBack(retFlag)
				if retFlag==true then
					if that.chatDialog and that.chatDialog.close then
						that.chatDialog:close()
					end
	                unionDrillVoApi:showMainDialog(3)
	                unionDrillVoApi:checkShowListOrInfo(4)
	            end
			end
			unionDrillVoApi:invitedHandler(callBack,chatVo.params.unionDrillDiff,chatVo.params.unionDrillRoomId)
		elseif type==122 then -- 军团集结邀请
			local layerNum = that.layerNum+1
			G_closeAllCommonDialog()
			armyGatherVoApi:openTargetTeam(layerNum, chatVo.params.aGatherRoomId, chatVo.params.aGatherType)
        elseif type==117 then
	    	if acNhscVoApi then
	    		local nhscVo = acNhscVoApi:getAcVo()
	    		local params=chatVo.params
		    	local nhscShareData = params.nhscShareData
	    		if nhscShareData.ownId and nhscVo then
		    		if(nhscVo.nhsc_a1 == nil or nhscVo.nhsc_a1 < nhscShareData.num)then
	                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_newTech_pNotEnought"), 30)
	                    return
	                end

	                if(nhscVo.join and string.sub(tostring(nhscVo.join),1,1) == "z")then
	                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v".. nhscVo.appear .."_nhsc_tab2_share_text_notice"), 30)
	                    return
	                end

	                if(nhscShareData.ownId==playerVoApi:getUid())then
	                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_v".. nhscVo.appear .."_nhsc_tab2_join_self_notice"), 30)
	                    return
	                end
	                
	                local function confirmHandler( ... )
		                local function getRewardCallback(fn, serverdata)
		                    local ret, sData = base:checkServerData(serverdata)
		                    print_r(sData, "nhsc_cypd")
		                    if ret == true then
		                        -- acVo:updateSpecialData(sData.data.nhsc)
		                        acNhscVoApi:daDian(7 + nhscShareData.boxType)
		                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
		                        -- that:updateUI()
		                    end
		                end
		                socketHelper:nhsc_cypd(nhscShareData.orderId, getRewardCallback)
	                end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("activity_v".. nhscVo.appear .."_nhsc_tab2_share_text_confirm",{nhscShareData.num,nhscShareData.senderName,nhscShareData.boxName}),nil,that.layerNum+1)
	            end
	        end
	    elseif type==G_reportShareType_peakArena then -- 巅峰竞技场   123   !!!!!!!!!!
	    	local params=chatVo.params
			peakArenaVoApi:showOtherReportDetail(that.layerNum+1,params.reportId)
		elseif type == 130 then -- 周年集运
	    	local params=chatVo.params
			-- 赠送字图
			local uid = params.znjyShareData.uid
			local wordID = params.znjyShareData.wordID
			local wordIndx = params.znjyShareData.wordIndex
			local rid = params.znjyShareData.rid -- 请求id
			local vo = acZnjyVoApi:getAcVo()
			if vo and vo.p and vo.p["znjy_p"..wordID] > 0 then
				local function requestCallback()
				end
				if playerVoApi:getUid() ~= uid then
					local function confirmFunc()
						local function requestCallback()
						end
						acZnjyVoApi:giveWord(wordID, uid, rid, requestCallback)    
					end
					local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmFunc,getlocal("dialog_title_prompt"),getlocal("ac_znjy_lb25", {rewardTb[wordIndx].name, chatVo.senderName}),nil,that.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
				end
			else
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_znjy_lb9"), 28)
			end
		elseif type == 131 then -- 抵抗叛军
			local params=chatVo.params
			local uid = params.defenceEmemyShareData.uid
			local bid = params.defenceEmemyShareData.bid
			local function callBack()
			end
			defenceEnemyVoApi:showHelpOtherSetTroopsDialog(self.layerNum, uid, bid, callBack)
		elseif type==132 then -- 五一集字
	    	local params=chatVo.params
			-- 赠送字图
			local uid = params.wyjzShareData.uid
			local wordID = params.wyjzShareData.wordID
			local wordIndx = params.wyjzShareData.wordIndex
			local rid = params.wyjzShareData.rid -- 请求id
			local vo = acWyjzVoApi:getAcVo()
			if vo and vo.p and vo.p["wyjz_p"..wordID] > 0 then
				local function requestCallback()
				end
				if playerVoApi:getUid() ~= uid then
					local function confirmFunc()
						local function requestCallback()
						end
						acWyjzVoApi:giveWord(wordID, uid, rid, requestCallback)    
					end
					local rewardTb = FormatItem(vo.acCfg.p1, nil, true)
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmFunc,getlocal("dialog_title_prompt"),getlocal("ac_znjy_lb25", {rewardTb[wordIndx].name, chatVo.senderName}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
				end
			else
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wyjz_lb9"), 28)
			end
		elseif type == 133 then
			local params = chatVo.params
			chatVoApi:clickLuckBag(params, ixs==1 and 1 or 2, that.layerNum, that, idx)
		elseif type == 134 then -- 欧米伽小队位置跳转
			local params=chatVo.params
			local omegaTeamBoss = params.paramTab.omegaTeamBoss

			if that.chatDialog and that.chatDialog.close then
				that.chatDialog:close()
			end
			if mainUI:changeToWorld()==true and omegaTeamBoss[1] and omegaTeamBoss[2] then
				worldScene:focus(omegaTeamBoss[1], omegaTeamBoss[2])
			end
		elseif type == 135 then -- 杂货铺活动跳转
			local params = chatVo.params
			local acKey = params.zhpShareData.acKey
			local acVo = activityVoApi:getActivityVo(acKey)
			local vo, acVoApi = activityVoApi2:getAcData(acKey)
			if acVo == nil or (acVo ~= nil and activityVoApi:isStart(acVo) == false) then -- 活动没开
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acOver"), 28)
			elseif playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit then -- 等级不够
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("chapterTask_jq38", {acVo.acCfg.levelLimit}), 28)
			elseif params.zhpShareData.codeWT and params.zhpShareData.codeWT < G_getWeeTs(base.serverTime) then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_zhp_lb_codeInvalid"), 28)
			else
				G_closeAllCommonDialog()
				local shareCode = params.zhpShareData.shareCode -- 分享码
				if acVoApi then
					if acKey == "stxd" then
						acStxdVoApi:showSelectSellNumSD2(that.layerNum, shareCode, params.zhpShareData.uid)
					else
						acVoApi:setCurZHPCode(shareCode)
						acVoApi:showDialog(4)
					end
				end
			end
		elseif type == 136 then -- 联合对抗分享信息
			local params = chatVo.params
			local senderUid = params.lhdkShareData.uid
			local lastShotTimes = params.lhdkShareData.curTotalNum

			local lhdkVo = activityVoApi:getActivityVo("lhdk")
			if lhdkVo == nil or (lhdkVo ~= nil and activityVoApi:isStart(lhdkVo) == false) then -- 活动没开
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acOver"), 28)
			elseif playerVoApi:getPlayerLevel() < lhdkVo.acCfg.levelLimit then -- 等级不够
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("chapterTask_jq38", {lhdkVo.acCfg.levelLimit}), 28)
			elseif params.lhdkShareData.uid and params.lhdkShareData.uid == playerVoApi:getUid() then
				G_showTipsDialog(getlocal("ac_lhdk_lbHelpSelf"))
			else
				if acLhdkVoApi then
					local function helpCallFunc()
						G_showTipsDialog(getlocal("ac_lhdk_lbHelpSuccess"))
						local helpKey = "acLhdk".."@"..senderUid.."@"..lastShotTimes
						acLhdkVoApi:setHelpFlagByKey(helpKey)

						if self and that.closeStatus==0 and that.tv then
							local recordPoint = that.tv:getRecordPoint()
							that.tv:reloadData()
							that.tv:recoverToRecordPoint(recordPoint)
						end

					end
					acLhdkVoApi:help(helpCallFunc, params.lhdkShareData.uid)
				end
			end
		elseif type == 137 then -- 装扮宝库分享
			local params = chatVo.params
			local senderUid = params.zbbkShareData.uid
			local treasureInfo = params.zbbkShareData.treasureInfo -- 宝库信息

			local zbbkVo = activityVoApi:getActivityVo("zbbk")
			if zbbkVo == nil or (zbbkVo ~= nil and activityVoApi:isStart(zbbkVo) == false) then -- 活动没开
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acOver"), 28)
			elseif playerVoApi:getPlayerLevel() < zbbkVo.acCfg.levelLimit then -- 等级不够
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("chapterTask_jq38", {zbbkVo.acCfg.levelLimit}), 28)
			else
				if acZbbkVoApi then
					G_closeAllCommonDialog()
					acZbbkVoApi:showDialog(4, treasureInfo)
				end
			end
		elseif type == 138 then
			local params = chatVo.params
			require("luascript/script/game/gamemodel/activity/acXnlhVoApi")
			acXnlhVoApi:showTeamInfo(params.xnlhInviteData.team,4,true,self)
		elseif type == 139 then -- 携友共进组队邀请
			acXygjVoApi:chatJoinTeam(self.layerNum+1,chatVo.params)
		elseif type == 140 then -- 双人成行拼单邀请
			local params = chatVo.params
			if params.srcxOrderData then
				local cellData = params.srcxOrderData
				local name = params.name
				local pic = params.picTb
				local layerNum = 3

				require("luascript/script/game/gamemodel/activity/acSrcxVoApi")
				if acSrcxVoApi:getAcVo() and (acSrcxVoApi:isEnd() == false) and cellData[2] then
					local vo = acSrcxVoApi:getAcVo()
					local cfg = vo.acCfg

					if isUserSelf == true then --自己的订单数据 只能从自己的活动数据里面找
						local function realSwitchSubTab(fn, data)
							local ret, sData = base:checkServerData(data)
							if ret == true and sData.data then
								acSrcxVoApi:updateData(sData.data)
								local vo = acSrcxVoApi:getAcVo()

								local isEfficient -- 订单是否还在（没被取消的）
								for k, v in pairs(vo.orderListTb) do
									if v[1] == cellData[1] then
										cellData = v
										isEfficient = true
										break
									end
								end
								G_closeAllSmallDialog()
								G_closeAllCommonDialog()
								acSrcxVoApi:main(layerNum)
								if isEfficient == true then
									acSrcxVoApi:openOrderDetailSD(isUserSelf,cellData,name,pic,layerNum+3)
								else
									G_showTipsDialog(getlocal("acSrcx_lb22"))
								end
							end
						end
						socketHelper:srcx_get(nil,nil,realSwitchSubTab)
					else --别人的订单数据 需要调get借口传特定参数从后端获取
						local function realSwitchSubTab(fn, data)
							local ret, sData = base:checkServerData(data)
							if ret == true and sData.data then
								if sData.data.order then
									--"order":["36","1","sc4","1734397145","6"] 唯一订单id 订单状态 拼单人 结束时间 拼单人头像
									--需要更新订单状态，拼单人及拼单人头像
									if sData.data.order[2] then
										cellData[5] = tonumber(sData.data.order[2])
									end
		
									if sData.data.order[3] and sData.data.order[3] ~= "" then
										cellData[6] = sData.data.order[3]
									end
		
									if sData.data.order[5] and sData.data.order[5] ~= "" then
										cellData[7] = sData.data.order[5]
									end
		
									G_closeAllSmallDialog()
									G_closeAllCommonDialog()
									acSrcxVoApi:main(layerNum+1)
									acSrcxVoApi:openOrderDetailSD(isUserSelf,cellData,name,pic,layerNum+3)
		
								else
									smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb14"), 30)
									do return end
								end
							end
						end
						socketHelper:srcx_get(nil,cellData[1],realSwitchSubTab)
					end
				else
					G_showTipsDialog(getlocal("backstage1986"), 28)
				end
			end
		elseif type == 142 then -- 佣兵挑战协助信息
			if ybtzVoApi:isOpen(true) == true then
				local params = chatVo.params
				if params.ybtzShareData then
					if params.ybtzShareData.isCallBoss == true then
						ybtzVoApi:showMainDialog(self.layerNum+1, nil, false, 1)
					else
						local function initCallack()
							local selectGrade = ybtzVoApi:getSelectGrade()
							if selectGrade == nil or selectGrade <= 0  then
								G_showTipsDialog(getlocal("yblz_tips_noSelect"))
								do return end
							end
	
							ybtzVoApi:showMonsterListSD(self.layerNum+1)
						end
						ybtzVoApi:initData(initCallack)
					end
				end
			end

		end
	end
end

function chatVoApi2:eventHandler(idx, six, that, tab2Idx)
	local msgNum=chatVoApi:getChatNum(six, nil,tab2Idx)
	if msgNum<=0 then
		do return end
	end
	local chatVo=chatVoApi:getChatVo(idx+1,six, nil, tab2Idx)
	if chatVo==nil then
		do return end
	end
	local msgData=chatVo.msgData
	local type=chatVo.type
	local content=chatVo.content
	if chatVo.showTranslate==false and chatVo.nativeLanguage  then
		content=chatVo.nativeLanguage
	end
	local params=chatVo.params
	if type==nil then
		do return end
	end
	
	local cell=CCTableViewCell:new()
	cell:autorelease()
    
	local vip=0
	if params and params.vip then
		vip=params.vip or 0
	end
	
	--军团职位
	local allianceRole
	if chatVo.subType == 3 and params and params.allianceRole then
		allianceRole = tonumber(params.allianceRole)
	end

	-- 军团名称
	local allianceName
	if chatVo.subType == 1 and params then
		if params.allianceName then
			allianceName = params.allianceName
		elseif params.aName then
			allianceName = params.aName
		end
	end

	if idx==0 then
		that.cellBgTab={}
		that.cellBgTab2={}
	end

	local isUser = false -- 是否是当前玩家发送的消息
    if chatVo.sender == playerVoApi:getUid() then
        isUser = true
    end

	local wSpace=5
	
	local width=msgData.width
	local height=msgData.height
	local isGm = false
	if GM_UidCfg and chatVo.sender and GM_UidCfg[chatVo.sender] == 1 then
	    isGm = true
	end
	
	local typeStr,color,icon=chatVoApi:getTypeStr(chatVo.subType,vip,isGm,params.masterMark)
    
    local cellW = G_VisibleSizeWidth-40
	local typeWidth=110--80--类型图标所占宽度
	local spSize=90--70--类型图标的尺寸
	local bottomSpace = 10--聊天内容框下面预留的空隙
	local timeSpace = 32--时间文字所占高度
	local arrowW = 17 -- 聊天框上小箭头的宽度
	local photoBoxAdd

	--如果需要玩家本人的头像信息永远显示成当前的
    if isUser then
    	photoBoxAdd = playerVoApi:getPicOther()
    elseif params.pic2 then
        photoBoxAdd = params.pic2
    end 

    local typeSp
    if params.pic ~= nil and params.pic ~= "" then
		local pic = params.pic
        if isUser then
            pic = playerVoApi:getPic()
		end
		-- typeSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
		typeSp = playerVoApi:getPlayerPhotoSpGroup(pic,photoBoxAdd,nil,nil,chatVo.sender,nil)
	end
	
	if typeSp == nil then
		typeSp = CCSprite:createWithSpriteFrameName(icon)
	end

	local typeScale=spSize/typeSp:getContentSize().width
	typeSp:setAnchorPoint(ccp(0.5,1))
    typeSp:setScale(typeScale)

	

    

    -- 时间
	local timeStr=G_chatTime(chatVo.time,true)
	local timeLabel=GetTTFLabel(timeStr,18)
	timeLabel:setAnchorPoint(ccp(1,0.5))
	cell:addChild(timeLabel,4)
	-- timeLabel:setColor(color)
	timeLabel:setColor(ccc3(132, 181, 212))
	-- timeLabel:setColor(ccc3(177, 223, 255))
	
	local topSpace,cellTotalH,msgBg,bgW,bgH,messageLabel
	
	local rect = CCRect(0, 0, 50, 50)
	local capInSet = CCRect(20, 20, 10, 10)
	local senderLabel
	local addlbx,addlby,addy=0,0,0
	local timeLbX = 0--时间显示在原来的基础上左移位置
	if type<=3 and chatVo.contentType~=3 then
		topSpace = 45--名称预留的空隙（上面的空隙10 + 名字文字的大小 + 名字与框间距）
		cellTotalH = height+bottomSpace+timeSpace+topSpace
		
        
        local typeSpY = cellTotalH - bottomSpace
		cell:addChild(typeSp,3)
		if isUser then
			typeSp:setPosition(cellW-typeWidth/2,typeSpY)
		else
			typeSp:setPosition(typeWidth/2,typeSpY)
		end

		bgW = width + arrowW + 20
		bgH = cellTotalH - bottomSpace - topSpace
        
        -- 信息背景条
        local bgImage
        if isUser then
        	bgImage = "chatMsgBgr.png"
        else
        	bgImage = "chatMsgBgl.png"
        end
        local bubbleCfg
        if photoBoxAdd and photoBoxAdd ~= "" then
			-- local posTb = {ccp(typeSp:getPositionX(),typeSp:getPositionY() - typeSp:getContentSize().height * typeScale * 0.5),ccp(typeSp:getPositionX() - typeSp:getContentSize().width * typeScale * 0.5,typeSp:getPositionY())}
			-- playerVoApi:createPhotoOthers(photoBoxAdd,posTb,spSize,4,cell)

			if photoBoxAdd[3] then
				bubbleCfg = playerVoApi:getPhotoCfgById(photoBoxAdd[3])
				if bubbleCfg and bubbleCfg.icon and bubbleCfg.icon ~= "" then
                    if isUser then
			        	bgImage = string.gsub(bubbleCfg.icon,"l.png","r.png")
			        else
			        	bgImage = bubbleCfg.icon
			        end
			    end
            end
		end
		local function msgBgClick(...)
			
		end
		if params.redBag and params.redBagTs then
			if isUser then
	            timeLabel:setPosition(ccp(cellW-typeWidth - 10 - bgW,bottomSpace+timeSpace/2))
			else
				timeLabel:setPosition(ccp(typeWidth + bgW + timeLabel:getContentSize().width + 10,bottomSpace+timeSpace/2))
			end

        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("redBag_chatMsgBg.png",CCRect(39, 46, 1, 1),msgBgClick)
            local icon = CCSprite:createWithSpriteFrameName("redBag_chatMsgIcon.png")
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(bgW/2,bgH-37)
            msgBg:addChild(icon)

            local openLb = GetTTFLabel(getlocal("redBag_open"),20)
            openLb:setAnchorPoint(ccp(0.5,0.5))
            openLb:setPosition(getCenterPoint(icon))
            icon:addChild(openLb)
            openLb:setColor(ccc3(199, 117, 44))

             local fontSize=22
		    if G_isLongLanguage()==true then
		        fontSize=16
		    end
            local getLb = GetTTFLabel(getlocal("redBag_clickToGet"),fontSize)
            getLb:setAnchorPoint(ccp(0.5,0.5))
            getLb:setPosition(bgW/2,25)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(229, 219, 158))

            local redGiftInfo = playerVoApi:getRedGiftInfoFromTb(params.redBag)
            if redGiftInfo then
	            if tonumber(redGiftInfo.uid) == playerVoApi:getUid() then
                    --该红包是我发出的
                    getLb:setString(getlocal("activity_chunjiepansheng_click_kan"))
	            else
		            if base.serverTime >= redGiftInfo.ts then
				    	getLb:setString(getlocal("redBag_notExist"))
				    else
				    	local isGrabed = false
                        if redGiftInfo.received == 1 then
                           isGrabed = true
                        end
			            if isGrabed == true then
			            	local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
						    rightIcon:setAnchorPoint(ccp(0.5,0.5))
						    rightIcon:setPosition(ccp(bgW + 50,bgH/2))
						    msgBg:addChild(rightIcon)
						    getLb:setString(getlocal("redBag_getSuccess"))
			            elseif redGiftInfo.status==2 then
                            getLb:setString(getlocal("redBag_allGet"))
					    end
		    	    end
		        end
		    elseif base.serverTime >= params.redBagTs then
		    	getLb:setString(getlocal("redBag_notExist"))
		    	getLb:setColor(G_ColorWhite)
		    elseif params.redBagAid then
		    	local selfAlliance=allianceVoApi:getSelfAlliance()
		    	local selfAid
                if(selfAlliance~=nil)then
                    selfAid=selfAlliance.aid
                end
                if selfAid and selfAid ~= tonumber(params.redBagAid) then
                    getLb:setString(getlocal("redBag_useChannel2"))
                    getLb:setColor(G_ColorWhite)
                end
		    end
		elseif params.fudai and params.fudaiTs then
				if isUserSelf then
		            timeLabel:setPosition(ccp(cellW-typeWidth - 10 - bgW,bottomSpace+timeSpace/2))
				else
					timeLabel:setPosition(ccp(typeWidth + bgW + timeLabel:getContentSize().width + 10,bottomSpace+timeSpace/2))
				end
				local bagStatus = acZsfdVoApi:getFudaiInformation(params.fudai)
				if bagStatus then
					if bagStatus == 1 or bagStatus == 2 then 
						msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("luxkyBg_chatMsgcivedBg.png",CCRect(1, 1, 1, 1),msgBgClick)
					end
				else
					msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("luxkyBg_chatMsgBg.png",CCRect(1, 1, 1, 1),msgBgClick)
				end
				if six==1 then
					table.insert(self.msgluckybg1, chatVo.index, msgBg)
				else
					table.insert(self.msgluckybg2, chatVo.index, msgBg)
				end

	            local openLb = GetTTFLabel(getlocal("activity_zsfd_open"),22)
	            openLb:setAnchorPoint(ccp(0.5,0.5))
	            openLb:setPosition(msgBg:getContentSize().width / 2 + 5,80)
	            msgBg:addChild(openLb)

	            local fontSize=22
			    if G_isLongLanguage()==true then
			        fontSize=16
			    end
                local getLb = GetTTFLabel(getlocal("activity_zsfd_clickrec"),fontSize)
	            getLb:setAnchorPoint(ccp(0.5,0.5))
	            getLb:setPosition(msgBg:getContentSize().width/2,25)
	            msgBg:addChild(getLb)
	            getLb:setColor(ccc3(229, 219, 158))
				
				local bagStatus = acZsfdVoApi:getFudaiInformation(params.fudai)
				if bagStatus == nil then
					G_addOneEff(msgBg, ccp(msgBg:getContentSize().width / 2, msgBg:getContentSize().height / 2), 14, "ac_zsfd_tixing_", {startIdx = 0,isOne = false,delay = 0.08, scale = 2.5, childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
				end
				if bagStatus then
					if bagStatus == 1 or bagStatus == 2 then
						getLb:setString(getlocal("activity_zsfd_clicklook"))
						openLb:setString(getlocal("activity_zsfd_look"))
						local rightIcon=CCSprite:createWithSpriteFrameName("luckyBag_tipSimple.png")
							rightIcon:setAnchorPoint(ccp(0.5,0.5))
							rightIcon:setPosition(ccp(msgBg:getContentSize().width/2 +120, 110))
							msgBg:addChild(rightIcon)
					end
			    elseif base.serverTime >= params.fudaiTs then
			    	getLb:setString(getlocal("activity_zsfd_end"))
			    	getLb:setColor(G_ColorWhite)
			    elseif params.fudaiAid then
			    	local selfAlliance=allianceVoApi:getSelfAlliance()
			    	local selfAid
                    if(selfAlliance~=nil)then
                        selfAid=selfAlliance.aid
                    end
                    if selfAid and selfAid ~= tonumber(params.fudaiAid) then
                        getLb:setString(getlocal("activity_zsfd_chat_msg"))
                        getLb:setColor(G_ColorWhite)
                    end
			    end
		elseif params.allianceshare and params.allianceshareTs then
			bgW=405
			bgH=97
			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAllianceshare.plist")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			
        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceshare_chatBkg.png",CCRect(39, 46, 1, 1),msgBgClick)

             local fontSize=25
		    if G_isLongLanguage()==true then
		        fontSize=20
		    end
            local getLb = GetTTFLabel(params.sendStr,fontSize)
            getLb:setAnchorPoint(ccp(0.5,0))
            getLb:setPosition(bgW*0.5,30)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))

            -- local numLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{params.curNum,params.maxNum}),20)
            -- numLb:setAnchorPoint(ccp(1,0))
            -- numLb:setPosition(bgW-10,5)
            -- msgBg:addChild(numLb)

            if base.serverTime >= params.allianceshareTs then
		    	getLb:setString(getlocal("redBag_notExist"))
		    	getLb:setColor(G_ColorWhite)
		    end
		elseif (params.sgshop and params.sgshopTs) or (params.double112018 and params.double112018Ts) or (params.double112019 and params.double112019Ts) then
			bgW=405
			bgH=97
			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSgshop.plist")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			
        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSgshop_chatBkg.png",CCRect(39, 46, 1, 1),msgBgClick)

             local fontSize=25
		    if G_isLongLanguage()==true then
		        fontSize=20
		    end
            local getLb = GetTTFLabel(params.sendStr,fontSize)
            getLb:setAnchorPoint(ccp(0.5,0))
            getLb:setPosition(bgW*0.5,30)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))

            if (params.sgshopTs and base.serverTime >= params.sgshopTs) or (params.double112018Ts and base.serverTime >= params.double112018Ts) or (params.double112019Ts and base.serverTime >= params.double112019Ts) then
		    	getLb:setString(getlocal("redBag_notExist"))
		    	getLb:setColor(G_ColorWhite)
		    end
		elseif params.anniversary2share and params.anniversary2shareTs then
			bgW=405
			bgH=97
			
			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAllianceshare.plist")
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary2.plist")
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        	msgBg = LuaCCSprite:createWithSpriteFrameName("acAnni_share.png",msgBgClick)

             local fontSize=25
		    if G_isLongLanguage()==true then
		        fontSize=20
		    end

            local getLb = GetTTFLabelWrap(params.sendStr,26,CCSizeMake(350, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
            getLb:setAnchorPoint(ccp(0.5,0.5))
            getLb:setPosition(bgW*0.5,45)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))

            -- local numLb = GetTTFLabel(getlocal("ac_allianceshare_lab11",{params.curNum,params.maxNum}),20)
            -- numLb:setAnchorPoint(ccp(1,0))
            -- numLb:setPosition(bgW-10,5)
            -- msgBg:addChild(numLb)

            if base.serverTime >= params.anniversary2shareTs then
		    	getLb:setString(getlocal("redBag_notExist"))
		    	getLb:setColor(G_ColorWhite)
		    end
		elseif params.pddShareData then
			-- bgW=405
			-- bgH=97

        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)

             local fontSize=25
		    -- if G_isLongLanguage()==true then
		    --     fontSize=20
		    -- end

            local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(350, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
            getLb:setAnchorPoint(ccp(0.5,0.5))
            getLb:setPosition(bgW*0.5,bgH/2)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))

            if base.serverTime >= params.pddShareData.et then
		    	getLb:setString(getlocal("activity_bindcontinueRecharge_over"))
		    	getLb:setColor(G_ColorWhite)
			end
		elseif params.znjyShareData then -- 周年集运
			bgW=405
			bgH=97

			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			G_ap("public/acZnjy/acZnjy",1)
			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acZnjy/acZnjy2.plist")
			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			
			local senderUid = params.znjyShareData.uid
			local wordID = params.znjyShareData.wordID
			local lbPosX = 30
			local bgStr1, bgStr2 = "acZnjy_chatSelfBkg.png", "acZnjy_chatOtherBkg.png"
			local vo = acZnjyVoApi:getAcVo()
			if vo and vo.appear == 2 then
				bgStr1, bgStr2 = "acZnjy2_chatSelfBkg.png", "acZnjy2_chatOtherBkg.png"
			end
			if vo and vo.appear == 5 then
				bgStr1, bgStr2 = "acZnjy5_chatSelfBkg.png", "acZnjy5_chatOtherBkg.png"
			end
			if vo and vo.appear == 6 then
				bgStr1, bgStr2 = "acZnjy6_chatSelfBkg.png", "acZnjy6_chatOtherBkg.png"
			end

			if playerVoApi:getUid() == senderUid then -- 自己发的
				lbPosX = 65
				msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr1,CCRect(39, 46, 1, 1),msgBgClick)
				G_addSp(msgBg, ccp(5, bgH/2), "acZnjy_icon_p"..wordID..".png", {anchorCcp=ccp(0.5,0.5)})
			else
				msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr2,CCRect(39, 46, 1, 1),msgBgClick)
				G_addSp(msgBg, ccp(400, bgH/2), "acZnjy_icon_p"..wordID..".png", {anchorCcp=ccp(0.5,0.5)})
			end

			local fontSize=25

			local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
			getLb:setAnchorPoint(ccp(0, 0.5))
			getLb:setPosition(lbPosX,bgH/2)
			msgBg:addChild(getLb)
			getLb:setColor(ccc3(240,218,168))
		elseif params.defenceEmemyShareData then
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)

			local fontSize=25
			if G_isLongLanguage()==true then
				fontSize=20
			end
			local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(350, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
			getLb:setAnchorPoint(ccp(0.5,0.5))
			getLb:setPosition(bgW*0.5,bgH/2)
			msgBg:addChild(getLb)
			getLb:setColor(ccc3(243,209,92))
		elseif params.wyjzShareData then
			bgW=405
			bgH=97

			CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acZnjy/acZnjy.plist")
			--CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acZnjy/acZnjy2.plist")
			spriteController:addPlist("public/acWyjz/acWyjz.plist")
			spriteController:addTexture("public/acWyjz/acWyjz.pvr.ccz")
			self.useWyjzPic = true
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			
			local senderUid = params.wyjzShareData.uid
			local wordID = params.wyjzShareData.wordID
			local lbPosX = 30
			local bgStr1, bgStr2 = "acWyjz_conL.png", "acWyjz_conR.png"
			-- local vo = acZnjyVoApi:getAcVo()

			if playerVoApi:getUid() == senderUid then -- 自己发的
				lbPosX = 65
				msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr1,CCRect(39, 46, 1, 1),msgBgClick)
				G_addSp(msgBg, ccp(5, bgH/2), "acWyjz_icon_p"..wordID..".png", {anchorCcp=ccp(0.5,0.5)})
			else
				msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgStr2,CCRect(39, 46, 1, 1),msgBgClick)
				G_addSp(msgBg, ccp(400, bgH/2), "acWyjz_icon_p"..wordID..".png", {anchorCcp=ccp(0.5,0.5)})
			end

            local fontSize=25

            local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
            getLb:setAnchorPoint(ccp(0, 0.5))
            getLb:setPosition(lbPosX,bgH/2)
            msgBg:addChild(getLb)
			getLb:setColor(ccc3(240,218,168))
		elseif params.nhscShareData then
			-- bgW=405
			-- bgH=97

        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)

             local fontSize=25
		    -- if G_isLongLanguage()==true then
		    --     fontSize=20
		    -- end

            local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(350, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
            getLb:setAnchorPoint(ccp(0.5,0.5))
            getLb:setPosition(bgW*0.5,bgH/2)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))

            if base.serverTime >= params.nhscShareData.et then
		    	getLb:setString(getlocal("activity_bindcontinueRecharge_over"))
		    	getLb:setColor(G_ColorWhite)
		    end
		elseif params.zhpShareData then
        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)
			local fontSize=G_getLS(25, 22)
			local getLb
			if params.zhpShareData and params.zhpShareData.acKey == "stxd" then
				local lbPosX = 30
				if playerVoApi:getUid() == senderUid then -- 自己发的
					lbPosX = 65
				end
				bgW = 423
				bgH=95
				getLb = G_addWrapLb(msgBg,ccp(lbPosX, bgH/2),params.message,fontSize,300,{lbType="left",anchorCcp=ccp(0,0.5)})
			else
				getLb = G_addWrapLb(msgBg,ccp(bgW*0.5,bgH/2),params.message,fontSize,350,{lbType="left",anchorCcp=ccp(0.5,0.5)})
			end
            getLb:setColor(ccc3(243,209,92))
            if params.zhpShareData.codeWT and G_getWeeTs(base.serverTime) > params.zhpShareData.codeWT then
		    	getLb:setString(getlocal("activity_bindcontinueRecharge_over"))
		    	getLb:setColor(G_ColorWhite)
			end
		elseif params.lhdkShareData then
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)
			msgBg:setOpacity(0)

			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acLhdk/acLhdkImages.plist")

			bgW=423
			bgH=95
			local senderUid = params.lhdkShareData.uid
			local lastShotTimes = params.lhdkShareData.curTotalNum
			local lbPosX = 30
			local bgStr1, bgStr2 = "acLhdk_chatSelf.png", "acLhdk_chatOther.png"
			local lbBg
			if playerVoApi:getUid() == senderUid then -- 自己发的
				lbPosX = 65
				lbBg = G_addSp(msgBg, ccp(bgW, bgH/2), bgStr1, {anchorCcp=ccp(1, 0.5), childNum=0})
			else
				lbBg = G_addSp(msgBg, ccp(0, bgH/2), bgStr2, {anchorCcp=ccp(0, 0.5), childNum=0})
				local lhdkVo = activityVoApi:getActivityVo("lhdk")
				if lhdkVo == nil or (lhdkVo ~= nil and activityVoApi:isStart(lhdkVo) == false) then -- 活动没开
				elseif playerVoApi:getPlayerLevel() < lhdkVo.acCfg.levelLimit then -- 等级不够
				elseif acLhdkVoApi then
					local helpKey = "acLhdk".."@"..senderUid.."@"..lastShotTimes
					local selfHelpLog = acLhdkVoApi:getHelpFlagByKey(helpKey)
					if selfHelpLog == 1 then
						G_addSp(lbBg, ccp(G_getW(lbBg)-70, 25), "ac_lhdk_helped.png", {anchorCcp=ccp(1, 0), childNum=0})
					end
				end
			end
			local fontSize=25
			local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
			getLb:setAnchorPoint(ccp(0, 0.5))
			getLb:setPosition(lbPosX,bgH/2)
			msgBg:addChild(getLb, 1)
			getLb:setColor(ccc3(34,43,61))
		elseif params.zbbkShareData then -- 装扮宝库活动分享
			bgW=405
			bgH=97
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)
			
			local showPic = params.zbbkShareData.showPic
			local senderUid = params.zbbkShareData.uid

			-- 大奖图标
			local lbPosX
			if showPic then
				local spX = 5
				lbPosX = 65
				if playerVoApi:getUid() ~= senderUid then
					lbPosX = 30
					spX = bgW
				end
				G_addSp(msgBg, ccp(spX, bgH/2), showPic, {anchorCcp=ccp(0.5,0.5)})
			end

			local fontSize=25
			local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
			getLb:setAnchorPoint(ccp(0,0.5))
			getLb:setPosition(lbPosX,bgH/2)
			msgBg:addChild(getLb)
			getLb:setColor(ccc3(243,209,92))
		elseif params.srcxOrderData then -- 双人成行分享信息
			bgW=385
			bgH=127
			addy=10
			cellTotalH = cellTotalH + 20

			CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSrcx/acSrcxImages.plist")

			local cellData = params.srcxOrderData
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName("acSrcx_chatBg.png",CCRect(39, 46, 1, 1),msgBgClick)
			require("luascript/script/game/gamemodel/activity/acSrcxVoApi")

			-- 标题
			G_addLb(msgBg, ccp(G_getW(msgBg)/2,G_getH(msgBg)-15), getlocal("activity_srcx_title"), G_getLS(19,16), {anchorCcp=ccp(0.5, 0.5)})
			
			if acSrcxVoApi and acSrcxVoApi:getAcVo() and (acSrcxVoApi:isEnd() == false) and cellData[2] then
				local vo = acSrcxVoApi:getAcVo()
				local cfg = vo.acCfg
				-- 道具图标
				local itemCfg = cfg.itemList[tonumber(string.sub(cellData[2],2,2))][cellData[2]]
				local rItem = FormatItem(itemCfg.r)[1]
				G_addItem(msgBg, self.layerNum, ccp(5,45), 70, rItem, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=3,showFdj=true,layerNum=self.layerNum})
				G_addWrapLb(msgBg, ccp(85,55), params.message, G_getLS(20,16), 290,{anchorCcp = ccp(0, 0.5),lbType="left"})
				local jumpToLb = G_addLb(msgBg, ccp(363,18), getlocal("jumpButton")..">>", G_getLS(18,16), {anchorCcp=ccp(1, 0.5),fColor=ccc3(243, 209, 92)})
			else
				G_addLb(msgBg, getCenterPoint(msgBg), getlocal("backstage1986"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
			end
		elseif params.ybtzShareData then
        	msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(39, 46, 1, 1),msgBgClick)
			local fontSize=25
			local getLb = GetTTFLabelWrap(params.message,fontSize,CCSizeMake(350, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,msgFont)
            getLb:setAnchorPoint(ccp(0.5,0.5))
            getLb:setPosition(bgW*0.5,bgH/2)
            msgBg:addChild(getLb)
            getLb:setColor(ccc3(243,209,92))
            if params.ybtzShareData.et and G_getWeeTs(base.serverTime) > params.ybtzShareData.et then
		    	getLb:setString(getlocal("activity_bindcontinueRecharge_over"))
		    	getLb:setColor(G_ColorWhite)
			end
        elseif bgImage then
        	if isUser then
	            timeLabel:setPosition(ccp(cellW-typeWidth - 10 - arrowW,bottomSpace+timeSpace/2))
			else
				timeLabel:setPosition(ccp(typeWidth + bgW - 10,bottomSpace+timeSpace/2))
			end
			msgBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgImage,CCRect(55, 30, 1, 1),msgBgClick)
		end 
		if bubbleCfg and bubbleCfg.id and (bubbleCfg.id == "e7" or bubbleCfg.id == "e8" or bubbleCfg.id == "e10") then
        	--旧版(e7、e8)
			-- bgW=bgW+35
			-- addy=10
			-- addlbx=20
        	if bubbleCfg.id == "e7" then
				bgW=bgW+25
				addy=13
				if isUser then
					addlbx=25
				else
					timeLbX=-10
				end
			elseif bubbleCfg.id == "e8" then
				bgW=bgW+23
				addy=8
				if isUser then
					addlbx=23
				else
					timeLbX=-12
				end
			else
				bgW=bgW+13--横向多出13
				addlby=-12--上部高出12
				if isUser then
					addlbx=13--横向多出13
				else
					timeLbX=15--横向下边内部多出15
				end
			end
		end
		if timeLbX ~= 0 then
			timeLabel:setPositionX(timeLabel:getPositionX()-timeLbX)
		end       	
		msgBg:setContentSize(CCSizeMake(bgW,bgH))		

		if isUser then
		    msgBg:setAnchorPoint(ccp(1,0.5))
		    msgBg:setPosition(ccp(cellW - typeWidth+1,bottomSpace+msgBg:getContentSize().height/2-addy))
		else
		    msgBg:setAnchorPoint(ccp(0,0.5))
		    msgBg:setPosition(ccp(typeWidth-1,bottomSpace+msgBg:getContentSize().height/2-addy))
		end
		msgBg:setTouchPriority(-(that.layerNum-1)*20-2)
        cell:addChild(msgBg,2)

		local function cellClick1(hd,fn,idx)
			if G_checkClickEnable()==false then
                do
                    return
                end
            end
			if that.tv:getIsScrolled()==true then
				do return end
			end
			base:setWait()
			if that.cellBgTab2 and that.cellBgTab2[idx] then
				-- local function touchCallback()
					if params.brType then
						if params.brType == 12 and params.report and SizeOfTable(params.report) > 0 then--异元战场没有战报数据的点击没效果
							that:cellClick(idx,params.brType)
						elseif params.brType ~= 12 then
							that:cellClick(idx,params.brType)
						end
					elseif params.isPeakArena==true then--巅峰竞技场 123 !!!!!!!!!
						that:cellClick(idx,G_reportShareType_peakArena)
					elseif params.serverWarTeam==1 then
						that:cellClick(idx,6)
					elseif params.isExpedition==true then
						that:cellClick(idx,5)
					elseif params.isAllianceWar==true then
						that:cellClick(idx,3)
					elseif params.report~=nil or params.reportId~=nil then
						that:cellClick(idx,2)
					elseif params.eId~=nil then
						that:cellClick(idx,100)
					elseif params.heroTrialData ~= nil then--将领试炼分享信息
						that:cellClick(idx,101)
					elseif params.weapon ~= nil then--异星武器分享信息
						that:cellClick(idx,102)
					elseif params.redBag then--钻石红包
						that:cellClick(idx,103)
					elseif params.allianceshare then--军团分享
						that:cellClick(idx,110)
					elseif params.anniversary2share then--周年庆2红色卡片分享
						that:cellClick(idx,111)
					elseif params.sgshop or params.double112019 then--闪购市场分享红包
						that:cellClick(idx,112)
					elseif params.domainWarScout ~= nil then -- 海域战争侦查
						that:cellClick(idx,113)
					elseif params.tenderProp ~= nil then -- 补给品分享
						that:cellClick(idx,114)
					elseif params.pddShareData ~= nil then--拼多多分享信息
						that:cellClick(idx,116)
					elseif params.nhscShareData ~= nil then--年货商船分享信息
						that:cellClick(idx,117)
					elseif params.double112018 then--团购市场分享红包
						that:cellClick(idx,115)
					elseif params.chipId ~= nil then--组件芯片
						that:cellClick(idx,118)
					elseif params.tacLotteryId ~= nil then--战术组件中邀请协助探宝
						that:cellClick(idx,119)
					elseif params.boatRaceShare==true then--异星武器分享信息
						that:cellClick(idx,120)
					elseif params.unionDrillRoomId~=nil then--联合军演邀请
						that:cellClick(idx,121)
					elseif params.aGatherRoomId~=nil then--军团集结邀请
						that:cellClick(idx,122)
					elseif params.znjyShareData~=nil then--周年集运请求字图
						that:cellClick(idx,130)
					elseif params.defenceEmemyShareData ~= nil then -- 抵抗叛军请求协防部队
						that:cellClick(idx,131)
					elseif params.wyjzShareData ~= nil then -- 五一集字分享
						that:cellClick(idx,132)
					elseif params.fudai ~= nil then  --福袋点击事件 [2021/06/21 by wangdongqi]
						that:cellClick(idx, 133)
					elseif params.zhpShareData~=nil then -- 杂货铺活动分享
						that:cellClick(idx, 135)
					elseif params.lhdkShareData ~= nil then -- 联合对抗助力
						that:cellClick(idx, 136)
					elseif params.zbbkShareData ~= nil then -- 装扮宝库分享
						that:cellClick(idx, 137)
					elseif params.xnlhInviteData ~= nil then -- 装扮宝库分享
						that:cellClick(idx, 138)
					elseif params.params and params.params.acXygjData then -- 携友共进组队邀请
						that:cellClick(idx, 139)
					elseif params.ybtzShareData ~= nil then -- 佣兵挑战小怪分享信息
						that:cellClick(idx, 142)
					else
						if params.message then
							self.copyStr=params.message
					    	local function touchFun()
					    		G_copyToClipboard(self.copyStr)
					    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb6"),30)
					    	end
					    	self.copyMaskSp=G_addScale9Sp(sceneGame, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), opacity=0, childNum=99, callFun=touchFun, layerNum=3} )

					    	local function hideFun()
					    		self.copyMaskSp:removeFromParentAndCleanup(true)
					    		self.copyMaskSp=nil
					    	end
					    	E_dealyFun(self.copyMaskSp, 0.2, hideFun)
					    end
					end
					base:cancleWait()
				-- end
				-- local fadeIn=CCFadeIn:create(0.2)
			 --    local fadeOut=CCFadeOut:create(0.2)
				-- local callFunc=CCCallFuncN:create(touchCallback)
			 --    local acArr=CCArray:create()
			 --    acArr:addObject(fadeIn)
			 --    acArr:addObject(fadeOut)
			 --    acArr:addObject(callFunc)
			 --    local seq=CCSequence:create(acArr)
				-- that.cellBgTab2[idx]:runAction(seq)
			end
		end
		local backSprie2 = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick1)
		backSprie2:ignoreAnchorPointForPosition(false);
		backSprie2:setAnchorPoint(ccp(0,0))
		backSprie2:setTag(chatVo.index)
		-- backSprie2:setIsSallow(false)
		backSprie2:setTouchPriority(-(that.layerNum-1)*20-2)
		if isUser then
			backSprie2:setPosition(ccp(0,0))
		else
			backSprie2:setPosition(ccp(120,0))
		end
		cell:addChild(backSprie2,1)
		backSprie2:setContentSize(CCSizeMake(G_SW-160,cellTotalH))
		backSprie2:setOpacity(0)
		table.insert(that.cellBgTab2,chatVo.index,backSprie2)

		local function cellClick0(hd,fn,idx)
			-- if G_checkClickEnable()==false then
   --              do
   --                  return
   --              end
   --          end
			-- if that.tv:getIsScrolled()==true then
			-- 	do return end
			-- end
			base:setWait()
			if that.cellBgTab and that.cellBgTab[idx] then
				-- local function touchCallback()
					that:cellClick(idx,1)
					base:cancleWait()
				-- end
				-- local fadeIn=CCFadeIn:create(0.2)
			 --    local fadeOut=CCFadeOut:create(0.2)
				-- local callFunc=CCCallFuncN:create(touchCallback)
			 --    local acArr=CCArray:create()
			 --    acArr:addObject(fadeIn)
			 --    acArr:addObject(fadeOut)
			 --    acArr:addObject(callFunc)
			 --    local seq=CCSequence:create(acArr)
				-- that.cellBgTab[idx]:runAction(seq)
			end
		end
		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick0)
		backSprie:ignoreAnchorPointForPosition(false);
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setTag(chatVo.index)
		-- backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(that.layerNum-1)*20-2)
		if isUser then
			backSprie:setPosition(ccp(G_SW-150,0))
		else
			backSprie:setPosition(ccp(0,0))
		end
		cell:addChild(backSprie,1)
		backSprie:setContentSize(CCSizeMake(120,cellTotalH))
		backSprie:setOpacity(0)
		table.insert(that.cellBgTab,chatVo.index,backSprie)
	
		local function showPlayerInfoHandler(hd,fn,idx)
			if G_checkClickEnable()==false then
                do
                    return
                end
            end
			if that.tv:getIsScrolled()==true then
				do return end
			end
			base:setWait()
			if that.cellBgTab and that.cellBgTab[idx] then
				local function touchCallback()
					that:cellClick(idx,1)
					base:cancleWait()
				end
				local fadeIn=CCFadeIn:create(0.2)
			    local fadeOut=CCFadeOut:create(0.2)
				local callFunc=CCCallFuncN:create(touchCallback)
			    local acArr=CCArray:create()
			    acArr:addObject(fadeIn)
			    acArr:addObject(fadeOut)
			    acArr:addObject(callFunc)
			    local seq=CCSequence:create(acArr)
				that.cellBgTab[idx]:runAction(seq)
			end
		end

		if chatVo.sender and chatVo.senderName then	--普通聊天和战报
			local nameStr=chatVoApi:getNameStr(type,chatVo.subType,chatVo.senderName,chatVo.reciverName,chatVo.sender,chatVo.reciver)
			if nameStr and allianceName and allianceName~="" then
				nameStr="["..allianceName.."] "..nameStr
			end
			senderLabel=GetTTFLabel(nameStr,G_getLS(22,18))
			
			local nameBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",capInSet,showPlayerInfoHandler)
			nameBgSp:ignoreAnchorPointForPosition(false)
			nameBgSp:setTag(chatVo.index)
			nameBgSp:setIsSallow(true)
			-- nameBgSp:setTouchPriority(-(that.layerNum-1)*20-2)
			cell:addChild(nameBgSp,2)
			nameBgSp:setContentSize(CCSizeMake(senderLabel:getContentSize().width + 10,senderLabel:getContentSize().height))
			nameBgSp:setOpacity(0)

			if isUser then
				senderLabel:setAnchorPoint(ccp(1,1))
				senderLabel:setPosition(ccp(cellW - typeWidth-arrowW,cellTotalH - 10))

				nameBgSp:setAnchorPoint(ccp(1,0.5))
				nameBgSp:setPosition(ccp(cellW - typeWidth-arrowW + 5,cellTotalH - 10 - senderLabel:getContentSize().height/2))
			else
				senderLabel:setAnchorPoint(ccp(0,1))
				senderLabel:setPosition(ccp(typeWidth+arrowW,cellTotalH - 10))

				nameBgSp:setAnchorPoint(ccp(0,0.5))
				nameBgSp:setPosition(ccp(typeWidth+arrowW - 5,cellTotalH - 10 - senderLabel:getContentSize().height/2))
			end
			cell:addChild(senderLabel,3)
			if chatVo.publicType then
				G_addSp(nameBgSp, ccp(0,15), "chat_btn4.png", {scale=0.6, anchorCcp=ccp(1,0.5)})
				senderLabel:setColor(G_ColorYellow)
			else
				senderLabel:setColor(color)
			end
			-- senderLabel:setColor(G_ColorWhite)				
            
            local iconsY = cellTotalH - 10 - senderLabel:getContentSize().height/2
			local iconsX 
			if isUser then
				iconsX = cellW-typeWidth - arrowW - senderLabel:getContentSize().width-5
			else
				iconsX = typeWidth+arrowW+senderLabel:getContentSize().width+5
			end
			--军衔
			local rankSp=nil
			local spScale=0.6
			local showRank=chatVoApi:isShowRank(params.rank)
			if showRank==true then
				local pic=playerVoApi:getRankIconName(params.rank)
				if pic then
					rankSp=CCSprite:createWithSpriteFrameName(pic)
					if rankSp then
		                rankSp:setScale(spScale)
		                cell:addChild(rankSp,2)
		                if isUser then
                            rankSp:setPosition(iconsX-rankSp:getContentSize().width/2*spScale,iconsY)
			                iconsX = iconsX - rankSp:getContentSize().width * spScale - 10
		                else
			                rankSp:setPosition(iconsX+rankSp:getContentSize().width/2*spScale,iconsY)
			                iconsX = iconsX + rankSp:getContentSize().width * spScale + 10
			            end
		            end
	            end
			end

			--军团职位图标
            if allianceRole then
				local rolePic,roleSp
				if allianceRole==0 then
		            rolePic = "soldierIcon.png"
		        elseif allianceRole==1 then
		            rolePic = "deputyHead.png"
		        elseif allianceRole==2 then
		            rolePic = "positiveHead.png"
		        end
		        if rolePic then
		        	roleSp = CCSprite:createWithSpriteFrameName(rolePic)
		        	roleSp:setAnchorPoint(ccp(0.5,0.5))
		        	cell:addChild(roleSp,2)
		        	if isUser then
                        roleSp:setPosition(iconsX - roleSp:getContentSize().width/2,iconsY)
			        	iconsX = iconsX - roleSp:getContentSize().width - 10
		        	else
			        	roleSp:setPosition(iconsX + roleSp:getContentSize().width/2,iconsY)
			        	iconsX = iconsX + roleSp:getContentSize().width + 10
			        end
		        end
		    end

			--vip
			local vipIcon=nil
			local vipIconY = typeSpY-typeSp:getContentSize().height*typeScale - 5
			if vip and vip~=0 and (G_curPlatName()~="9007001" and G_curPlatName()~="9007002" and G_curPlatName()~="9007012" and G_curPlatName()~="9007006" and G_curPlatName()~="9007008" and G_curPlatName()~="9007010" and G_curPlatName()~="9007013" and G_curPlatName()~="9007015" and G_curPlatName()~="9007017" and G_curPlatName()~="9007019" and G_curPlatName()~="9007021" and G_curPlatName()~="9007023") then
                vipIcon = CCSprite:createWithSpriteFrameName("chatVip"..vip..".png")
                vipIcon:setAnchorPoint(ccp(0.5,1))
				if isUser then
					vipIcon:setPosition(cellW-typeWidth/2,vipIconY)
				else
					vipIcon:setPosition(typeWidth/2,vipIconY)
				end
                cell:addChild(vipIcon,3)
			end

			--跨服战排名前3名称号图标
			local wrIcon=nil
			local iconScale=0.5
			local serverWarRank=params.wr or 0
			local startTime=params.st or 0
			if serverWarRank and serverWarRank>0 and startTime and startTime>0 and serverWarPersonalVoApi then
				local icon,sType=serverWarPersonalVoApi:getRankIcon(serverWarRank,startTime)--"serverWarTopMedal1.png",1
				if icon and (sType==1 or sType==2) then
					if sType==1 then
						wrIcon=CCSprite:createWithSpriteFrameName(icon)
					elseif sType==2 then
						wrIcon=GraySprite:createWithSpriteFrameName(icon)
					end
					if wrIcon then
		                wrIcon:setScale(iconScale)
		                if isUser then
                            wrIcon:setPosition(iconsX - wrIcon:getContentSize().width * iconScale/2,iconsY)
		                else
			                wrIcon:setPosition(iconsX + wrIcon:getContentSize().width * iconScale/2,iconsY)
			            end
		                cell:addChild(wrIcon,2)
		            end
	            end
			end
		end
		if params.fudai or params.redBag or params.allianceshare or params.sgshop or params.anniversary2share or params.nhscShareData or params.pddShareData or params.double112018 or params.double112019 or params.znjyShareData or params.wyjzShareData or params.zhpShareData or params.lhdkShareData or params.zbbkShareData or params.ybtzShareData then
			return cell
		end
		--需要前端翻译
		if chatVo.contentType==1 and base.ifChatTransOpen==1 then
			local switchLb
			if chatVo.showTranslate==false then
				switchLb=GetTTFLabel("["..getlocal("translate_origin").."]",16)
			else
				switchLb=GetTTFLabel(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}),16)
			end
			switchLb:setTag(823)
			-- switchLb:setColor(G_ColorGreen)
			switchLb:setColor(ccc3(0,219,160))
			switchLb:setAnchorPoint(ccp(1,0.5))
			local transBtn,transIcon
			   local function onTranslate(hd,fn,tag)

			   		local function translateCallback(tData)
			   			print("tData...",tData)
						if tData==nil then
							do return end
						end
						if self and that.closeStatus==0 and chatVo.nativeLanguage==nil then
							chatVo.nativeLanguage=tData
							chatVo.showTranslate=false
							local messageLabelT=GetTTFLabelWrap(tData,26,CCSizeMake(width-40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
							local heightT=messageLabelT:getContentSize().height
							if heightT>msgData.height then
								chatVo.msgData.height=heightT+1
							end 
							
							if  self and that.closeStatus==0 and that.tv then
								self.msgluckybg1 = {}
								self.msgluckybg2 = {}
								local recordPoint = that.tv:getRecordPoint()
				            	that.tv:reloadData()
				            	that.tv:recoverToRecordPoint(recordPoint)
				            end
							--[[
							local transM=chatVo.nativeLanguage
							local msgFont=nil
							--处理ios表情在安卓不显示问题
							if G_isIOS()==false then
								if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
									width=width+10
								end
								if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
									local tmpTb={}
									tmpTb["action"]="EmojiConv"
									tmpTb["parms"]={}
									tmpTb["parms"]["str"]=transM
									local cjson=G_Json.encode(tmpTb)
									transM=G_accessCPlusFunction(cjson)
								end
							end
							print("1111111")
							if self and messageLabel then
								print("22222")
								if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
						           print("33333",transM,color,G_formatChatMsgForChatLook(transM,color))
						            messageLabel:setString(G_formatChatMsgForChatLook(transM,color))
		                        	print("44444")
		                        else
		                        	print("55555")
									messageLabel:setString(transM)
									print("66666")
								end
							end
							--]]
							
						end
					end

					
					if chatVo.showTranslate==true then
						if chatVo.nativeLanguage==nil then
							local contentM=chatVo.content
							
							--that.waitTransCount= that.waitTransCount+1
							chatVoApi:translateFrom(contentM,chatVo.params.language,translateCallback)
						end
					end
					local content=chatVo.content
					if chatVo.showTranslate==true and chatVo.nativeLanguage then
						content=chatVo.nativeLanguage
					end

					if chatVo.showTranslate==true then
						chatVo.showTranslate=false
					else
						chatVo.showTranslate=true
					end
					if(switchLb)then
						if(chatVo.showTranslate==false)then
							switchLb:setString("["..getlocal("translate_origin").."]")
						else
							switchLb:setString(getlocal("translate_from",{platCfg.platCfgLanDesc[G_getCurChoseLanguage()]}))
						end
						if(transBtn)then
							transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
							switchLb:setPosition(transBtn:getContentSize().width - 5,20)
							local tag = 1
							if transIcon then
								tag = transIcon:getTag()
								transIcon:removeFromParentAndCleanup(true)
								transIcon = nil
							end
							if tag == 1 then
								tag = 2 
							else
								tag = 1
							end
							transIcon = CCSprite:createWithSpriteFrameName("translateBtn"..tag..".png")
							transIcon:setAnchorPoint(ccp(0,0.5))
							transIcon:setPosition(0,20)
							transIcon:setTag(tag)
							transBtn:addChild(transIcon)
						end
					end
					
					local msgFont=nil
					--处理ios表情在安卓不显示问题
					if G_isIOS()==false then
						if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
							width=width+10
						end
						if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
							local tmpTb={}
							tmpTb["action"]="EmojiConv"
							tmpTb["parms"]={}
							tmpTb["parms"]["str"]=content
							local cjson=G_Json.encode(tmpTb)
							content=G_accessCPlusFunction(cjson)
							msgFont=G_EmojiFontSrc
						end
					end
					if(messageLabel)then
						if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
				            messageLabel:setString(G_formatChatMsgForChatLook(content,color))
                        else
							messageLabel:setString(content)
						end
					end
					
				end
				transBtn=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),onTranslate)
				transBtn:setTag(chatVo.index)
				transBtn:setContentSize(CCSizeMake(switchLb:getContentSize().width + 40,40))
				transBtn:setTouchPriority(-(that.layerNum-1)*20-3)
				transBtn:setAnchorPoint(ccp(1,0.5))
				transBtn:setOpacity(0)
				local px,py = timeLabel:getPosition()
				transBtn:setPosition(px - timeLabel:getContentSize().width,py)
				cell:addChild(transBtn,5)

				switchLb:setAnchorPoint(ccp(1,0.5))
				switchLb:setPosition(transBtn:getContentSize().width - 5,20)
				transBtn:addChild(switchLb)
                

				transIcon = CCSprite:createWithSpriteFrameName("translateBtn1.png")
				transIcon:setAnchorPoint(ccp(0,0.5))
				transIcon:setPosition(0,20)
				transBtn:addChild(transIcon)
				transIcon:setTag(1)

		end
	else--系统公告
		local typeFlag = 0-->1可点击打开详情信息面板 1 红包  2 军团招贤纳士
		if params.paramTab then
			if params.paramTab.redid and params.paramTab.redid>0 then
				typeFlag = 1
		    elseif params.paramTab.functionStr and params.paramTab.functionStr=="alre" then
            	typeStr=getlocal("alliance_recruitment")
            	typeFlag = 2
			elseif params.paramTab.functionStr and params.paramTab.functionStr=="map" and params.paramTab.omegaTeamBoss then
				typeFlag = 3
            end
        end
		timeSpace = 10
		topSpace = 45--名称预留的空隙（上面的空隙10 + 名字文字的大小 + 名字与框间距）
		cellTotalH = height+bottomSpace+timeSpace+topSpace
		local arrowW = 17 -- 聊天框上小箭头的宽度
        
        local typeSpY = cellTotalH - bottomSpace
		cell:addChild(typeSp,3)

		typeSp:setPosition(typeWidth/2,typeSpY)

		local noticeLabel=GetTTFLabel(typeStr,26)
		noticeLabel:setAnchorPoint(ccp(0,1))
		noticeLabel:setPosition(ccp(typeWidth + arrowW,cellTotalH - 10))
		cell:addChild(noticeLabel,3)
		noticeLabel:setColor(color)
        
        timeLabel:setColor(color)
		-- timeLabel:setPosition(ccp(cellW - 35,cellTotalH - bottomSpace - noticeLabel:getContentSize().height/2))
		timeLabel:setPosition(ccp(typeWidth + arrowW + noticeLabel:getContentSize().width + 10 + timeLabel:getContentSize().width,cellTotalH - bottomSpace - noticeLabel:getContentSize().height/2))

		if typeFlag >0 then
			local function cellClick2(hd,fn,idx)
				if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
				if that.tv:getIsScrolled()==true then
					do return end
				end
				base:setWait()
				if that.cellBgTab and that.cellBgTab[idx] then
					local function touchCallback()
						if typeFlag == 1 then
							that:cellClick(idx,4)
						elseif typeFlag == 2 then
                            that:cellClick(idx,7)
						elseif typeFlag == 3 then
							that:cellClick(idx,134)
						end
						base:cancleWait()
					end
					local fadeIn=CCFadeIn:create(0.2)
				    --local delay=CCDelayTime:create(2)
				    local fadeOut=CCFadeOut:create(0.2)
					local callFunc=CCCallFuncN:create(touchCallback)
				    local acArr=CCArray:create()
				    acArr:addObject(fadeIn)
				    --acArr:addObject(delay)
				    acArr:addObject(fadeOut)
				    acArr:addObject(callFunc)
				    local seq=CCSequence:create(acArr)
					that.cellBgTab[idx]:runAction(seq)
				end
			end
			local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",capInSet,cellClick2)
			backSprie:ignoreAnchorPointForPosition(false);
			backSprie:setAnchorPoint(ccp(0,0))
			backSprie:setTag(chatVo.index)
			backSprie:setIsSallow(false)
			backSprie:setTouchPriority(-(that.layerNum-1)*20-2)
			backSprie:setPosition(ccp(0,0))
			cell:addChild(backSprie,1)
			backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,cellTotalH))
			backSprie:setOpacity(0)
			table.insert(that.cellBgTab,chatVo.index,backSprie)
		end
	end
	local msgFont=nil
	--处理ios表情在安卓不显示问题
	if G_isIOS()==false then
		-- if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
		-- 	width=width+10
		-- end
		if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
			local tmpTb={}
			tmpTb["action"]="EmojiConv"
			tmpTb["parms"]={}
			tmpTb["parms"]["str"]=content
			local cjson=G_Json.encode(tmpTb)
			content=G_accessCPlusFunction(cjson)
			msgFont=G_EmojiFontSrc
		end
	end
    
    local isTTFLabel = false
    local msgX
    if isUser then
    	msgX = 10
    else
    	msgX = arrowW + 10
    end
    if G_isShowChatLook() and chatVo.contentType and chatVo.contentType==1 and string.find(content,"#")~=nil then
        messageLabel=LuaRichText:create()
        messageLabel:setTextWidth(width)
		
        messageLabel:setString(G_formatChatMsgForChatLook(content,color))
    else
        messageLabel=GetTTFLabelWrap(content,26,CCSizeMake(width, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,msgFont)
    	isTTFLabel = true
    end
	if chatVo.contentType and chatVo.contentType==2 then --战报
		if messageLabel and messageLabel.setColor then
			messageLabel:setColor(G_ColorYellow)--ccc3(246, 235, 0)
		end
	else
        if G_isShowChatLook()==false or isTTFLabel==true then
        	if messageLabel and messageLabel.setColor then
                messageLabel:setColor(color)
            end
        end
	end
	if chatVo.publicType then
		messageLabel:setColor(G_ColorYellow)
	end
    if type<=3 and chatVo.contentType~=3 then
        messageLabel:setPosition(ccp(msgX+addlbx,bgH-10+addlby))
        messageLabel:setAnchorPoint(ccp(0,1))
        msgBg:addChild(messageLabel)
        if chatVo.waitFlag ~= 0 then
        	--重发聊天消息
        	local function repeatSend(tag,object)
        		if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
				if that.tv:getIsScrolled()==true then
					do return end
				end
				PlayEffect(audioCfg.mouseClick)
				local function realRepeatSend()
				    local saveData = that.waitTipTb["c"..(tag-2000)]
					if saveData == nil then
						do return end
					end
					
					local chatVo = saveData[1]
					local repeatBtn = saveData[2]
				    if chatVo == nil or repeatBtn == nil then
				    	do return end
				    end


				    --检测是否被禁言
					if chatVoApi:canChat(that.layerNum)==false then
						do return end
					end

					local playerLv=playerVoApi:getPlayerLevel()
			        local timeInterval=playerCfg.chatLimitCfg[playerLv] or 0
					local diffTime=0
					if base.lastSendTime then
						diffTime=base.serverTime-base.lastSendTime
					end

					if diffTime>0 and diffTime<timeInterval then
						smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,that.layerNum+3)
						do return end
					end

					local sender=playerVoApi:getUid()
					local senderName=tostring(playerVoApi:getPlayerName())

			        local allianceName
			        local allianceRole
			        local allianceVo
			        if allianceVoApi:isHasAlliance() then
			            allianceVo=allianceVoApi:getSelfAlliance()
			            allianceName=allianceVo.name
			            allianceRole=allianceVo.role
			        end

			        local params=chatVo.params
			        params.message=chatVo.originalContent
			        params.level=playerVoApi:getPlayerLevel()
			        params.rank=playerVoApi:getRank()
			        params.power=playerVoApi:getPlayerPower()
			        params.uid=sender
			        params.name=senderName
			        params.pic=playerVoApi:getPic()
			        params.ts=base.serverTime
			        params.allianceName=allianceName
			        params.allianceRole=allianceRole
			        params.vip=playerVoApi:getVipLevel()
			        params.language=G_getCurChoseLanguage()
			        params.wr=playerVoApi:getServerWarRank()
			        params.st=playerVoApi:getServerWarRankStartTime()

					repeatBtn:stopAllActions()
	    			repeatBtn:removeFromParentAndCleanup(true)
	    			that.waitTipTb["c"..(tag-2000)] = nil
	    			repeatBtn = nil

					chatVoApi:removeChatVoByIndex(chatVo.index,six,chatVo.subType)

					if chatVo.subType == 1 then
					   	chatVoApi:sendChatMessage(six,sender,senderName,0,"",params)
					elseif chatVo.subType == 2 then
					    chatVoApi:sendChatMessage(0,sender,senderName,chatVo.reciver,chatVo.reciverName,params)
					elseif chatVo.subType == 3 then
						if allianceVo and allianceVo.aid then
							chatVoApi:sendChatMessage(allianceVo.aid+1,sender,senderName,0,"",params)
						end
					end						
			    end
			    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),realRepeatSend,getlocal("dialog_title_prompt"),getlocal("repeatSendMsg"),nil,that.layerNum+2)
        	end

        	local function showRepeatBtn(chatVo1)
			    local repeatSp = GetButtonItem("IconTip.png","IconTip.png","IconTip.png",repeatSend,chatVo1.index + 2000)
				repeatSp:setAnchorPoint(CCPointMake(0.5,0.5))
				repeatSp:setScale(1.8)
		        local sendBtn=CCMenu:createWithItem(repeatSp)
				sendBtn:setPosition(ccp(msgBg:getPositionX()-55 - msgBg:getContentSize().width,msgBg:getContentSize().height/2+5))
				cell:addChild(sendBtn,21)
				sendBtn:setTouchPriority(-(that.layerNum-1)*20-2)
				that.waitTipTb["c"..chatVo1.index] = {chatVo1,repeatSp}
			end
			
			if chatVo.waitFlag == 1 then--未确认是否发送成功
               -- loading背景光圈
			    local loadingBgSp = CCSprite:createWithSpriteFrameName("loading_circle.png")
			    loadingBgSp:setAnchorPoint(ccp(0.5,0.5))
			    loadingBgSp:setScale(0.5)
			    loadingBgSp:setPosition(ccp(msgBg:getPositionX()-55 - msgBg:getContentSize().width,msgBg:getContentSize().height/2+5))
			    cell:addChild(loadingBgSp,20)
			    that.waitTipTb["c"..chatVo.index] = {chatVo,loadingBgSp}
			    loadingBgSp:setVisible(false)

			    local function showRepeatSp()
			    	loadingBgSp:setVisible(true)
			    	loadingBgSp:stopAllActions()
			    	
					local function showBtn()
						local chatIndex = loadingBgSp:getTag()
						if chatIndex then
							chatIndex = chatIndex - 1000
						end							
                        loadingBgSp:stopAllActions()
						loadingBgSp:removeFromParentAndCleanup(true)
				    	loadingBgSp = nil

				    	local saveData = that.waitTipTb["c"..chatIndex]
                        if saveData == nil then
                        	do return end
                        end

                        local chatVo0 = saveData[1]
						if chatVo0 == nil then
							do return end
						end

						if chatVo0.waitFlag == 1 then
							showRepeatBtn(chatVo0)
							chatVo0.waitFlag = 2
						end
					end

					local showFunc=CCCallFunc:create(showBtn)
					local delay = CCDelayTime:create(chatVoApi.DELAY_TIME_2)--3
					local seq = CCSequence:createWithTwoActions(delay,showFunc)

					-- 光圈一直转
				    local rotate = CCRotateBy:create(0.5,90)
				    local rotateForever = CCRepeatForever:create(rotate)
					loadingBgSp:runAction(rotateForever)
					loadingBgSp:runAction(seq)
				end
				local showFunc=CCCallFunc:create(showRepeatSp)
				local delay = CCDelayTime:create(chatVoApi.DELAY_TIME_1)--1
				local seq = CCSequence:createWithTwoActions(delay,showFunc)				    
			    loadingBgSp:runAction(seq)
			    loadingBgSp:setTag(1000 + chatVo.index)
			elseif chatVo.waitFlag == 2 then--确认未发送成功
				showRepeatBtn(chatVo)
            end
		end
    else
        messageLabel:setAnchorPoint(ccp(0,1))
        messageLabel:setPosition(typeWidth+arrowW,cellTotalH - topSpace)
        cell:addChild(messageLabel)
    end

    return cell
end

-- 聊天条点击处理
function chatVoApi2:addChatCellClkHandler(tv, chatVo, layerNum, height, hSpace, cellBgTab, params)
	

	return backSprie
end

-- 获取聊天的每条展示，包括头像和聊天内容
function chatVoApi2:getChatCell()
	
end

-- 获取聊天的玩家头像名称部分展示
function chatVoApi2:getPlayerSp()
	local bkg=CCNode:create()
end

function chatVoApi2:tick(that, six, isTab1)
	local selectedLanguage=nil
	if isTab1 then
		selectedLanguage=chatVoApi:getSelectedLanguage()
	end

	if that.waitTipTb and SizeOfTable(that.waitTipTb) > 0 then
    	for k,v in pairs(that.waitTipTb) do
    		if v and v[1].waitFlag == 0 then
    			if v[2] then
	    			local icon = tolua.cast(v[2],"CCSprite")
	    			if icon then
		    			icon:stopAllActions()
		    			icon:removeFromParentAndCleanup(true)
		    		end
		    	end
		    	that.waitTipTb[k] = nil
				break
    		end
    	end
    end 
	local hasMore,overMore=chatVoApi:hasMore(six,selectedLanguage)
    -- print("has.........", chatVoApi:getHasNewData(six,selectedLanguage), hasMore,overMore)
    if chatVoApi:getHasNewData(six,selectedLanguage)==true or hasMore==true then
        local recordPoint = that.tv:getRecordPoint()
        -- local hasMore,overMore=chatVoApi:hasMore(six,selectedLanguage)
		if hasMore==false then
			local isMaxMore=chatVoApi:getMaxMore(six,selectedLanguage)
			if isMaxMore==true then
				that.tv:removeCellAtIndex(0)
				chatVoApi:setMaxMore(six,false,selectedLanguage)
			end
			local msgNum=chatVoApi:getChatNum(six,selectedLanguage)
			that.tv:insertCellAtIndex(msgNum-1)
		end

	    if isTab1 then
	    	local chatVo=chatVoApi:getChatVo(msgNum,six)
			if chatVo then
				local params=chatVo.params
				if params.redBag and params.redBagTs then
					--有新的红包
	                if base.commonDialogOpened_WeakTb["chatDialog"]~=nil then
		                base.commonDialogOpened_WeakTb["chatDialog"]:showOrHideRedGiftIcon(true,0)
	                end
				end
				if params.fudai and params.fudaiTs then
					--有新的福袋
					if base.commonDialogOpened_WeakTb["chatDialog"]~=nil then
						base.commonDialogOpened_WeakTb["chatDialog"]:showOrHideLuckBagIcon(true,0)
					end
				end
			end
	    	if eventDispatcher then
				eventDispatcher:dispatchEvent("dimensionalWarMap.chat",{})
			end
		end

	    chatVoApi:setNoNewData(six,selectedLanguage)
	    if that.isFirst then
	        that.isFirst=false
	    else
	    	if hasMore==true and overMore==true then
	    		that.tv:reloadData()
	    		recordPoint.y=that.tvH
	    		chatVoApi:setNoNewData2(six)
	    	else
	    		that.tv:recoverToRecordPoint(recordPoint)
	    	end
	    end   
	end 
end

-- 使用红包
function chatVoApi2:showUseRedBag(layerNum)
	local num1=bagVoApi:getItemNumId(3306)
	local num2=bagVoApi:getItemNumId(3309)
	local num3=bagVoApi:getItemNumId(3311)

	if num1==0 and num2==0 and num3==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb1"),30)
		do return end
	end

	local rdTb = {
            {p={{p3306=1,index=1}}},
            {p={{p3309=1,index=2}}},
            {p={{p3311=1,index=3}}},
        }
	local titleStr=getlocal("activity_xinchunhongbao_giftTitle")
	require "luascript/script/game/scene/gamedialog/activityAndNote/showChatUseRedBagDialog"
    local sd=showChatUseRedBagDialog:new()
    sd:init(layerNum+1, rdTb, titleStr)
end

-- 发送公告
function chatVoApi2:sendNote(layerNum)
	local openLv=10
	if playerVoApi:getPlayerLevel()<openLv then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb9",{openLv}),30)
	else
		require "luascript/script/game/scene/gamedialog/activityAndNote/showChatSendDialog"
	    local sd=showChatSendDialog:new()
	    sd:init(layerNum+1)
	end
end



