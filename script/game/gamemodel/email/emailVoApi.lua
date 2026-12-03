emailVoApi={
	receive={},
	report={},
	send={},
	--unreadNum=0,
	unreadData={},
	--refreshFlag={},
    maxNum={receive=200,report=100,send=200},
	needRefreshData=false,

	blackListNum = 0, -- 黑名单内的邮件个数,未读邮件数量减去黑名单的数量，就是当前应该显示的数量
}

function emailVoApi:clear(type)
	if type==1 then
	    for k,v in pairs(self.receive) do
	        self.receive[k]=nil
	    end
		self.receive={}
		-- 清除黑名单的邮件个数
		self.blackListNum = 0
	elseif type==2 then
	    for k,v in pairs(self.report) do
	        self.report[k]=nil
	    end
		self.report={}
	elseif type==3 then
	    for k,v in pairs(self.send) do
	        self.send[k]=nil
	    end
		self.send={}
	end
end
function emailVoApi:clearUnreadData()
	if self.unreadData~=nil then
		for k,v in pairs(self.unreadData) do
			self.unreadData[k]=nil
		end
		self.unreadData=nil
	end
	self.unreadData={}
end
function emailVoApi:clearEmails()
	self:clear(1)
	self:clear(2)
	self:clear(3)
	self:clearUnreadData()
	--self.unreadNum=0
    --self.refreshFlag={}
end

function emailVoApi:formatData(data)
	for k,v in pairs(data) do
		local key=nil
		local etype=1
		if k=="inbox" then
			key="receive"
			etype=1
		elseif k=="report" then
			key="report"
			etype=2
		elseif k=="sent" then
			key="send"
			etype=3
		end
		if key then
			if self[key]==nil then
				self[key]={}
			end
			if self[key].flag==nil or self[key].flag==-1 then
				self:clear(etype)
				if etype==2 then
					reportVoApi:deleteAll()
				end
				self:setFlag(etype,1)
			elseif self[key].flag~=0 then
				self:setFlag(etype,0)
			end

			if v and v.flag then
				-- 设置一键领取的状态标记
				local readedAllFlag = v.flag or 0
				self:setReadedAllFlag(1, tonumber(readedAllFlag))
			end

			if v and v.mc then
				self[key].mc=tonumber(v.mc)
			end
			if self[key].mc==nil then
				self[key].mc=0
			end

			if v and v.maxrows then
				self[key].mailNum=tonumber(v.maxrows)
			end
			if self[key].mailNum==nil then
				self[key].mailNum=0
			end
			if self[key].mails==nil then
				self[key].mails={}
			end
			local mails
			if v and v.mails then
				mails=v.mails
			end
			local blackList = nil
			if etype==1 then
				blackList = G_getBlackList()
			end
			if mails then
				require "luascript/script/game/gamemodel/email/emailVo"
                for i,j in pairs(mails) do
                	local blackListFlag = false
                	-- 屏蔽列表  黑名单
					if blackList and SizeOfTable(blackList)>0 then
						for blackIdx,blackVo in pairs(blackList) do
							if tonumber(j.sender)==tonumber(blackVo.uid) and tostring(j.from)==tostring(blackVo.name) then
								self.blackListNum = self.blackListNum + 1
								blackListFlag = true
								do break end
							end
						end
					end
					if blackListFlag==false then
						local eid=tonumber(j.eid)
						local email=self:getEmailByEid(etype,eid)
						if email==nil or SizeOfTable(email)==0 then
					        local vo = emailVo:new()
							local sender=tonumber(j.sender) or 1
							local from=j.from or getlocal("scout_content_system_email")
							local title=j.title or ""
							local resultValue--战斗结果，只有改造后的战报中才会用到
							


							--锁定状态
							local lockState = 0
							if j.mlock then
								lockState = tonumber(j.mlock)
							end

							if sender==0 then
								from=getlocal("scout_content_system_email")
								if j.title and tonumber(j.title) == -1 then
									title=getlocal("recharge_email_title")
								elseif j.title and tonumber(j.title) == -2 then
									title=getlocal("ac_subscribe_email_title")
								elseif j.title and tonumber(j.title) == -3 then
									title=getlocal("ac_zglb_email_title")
								elseif j.title and tonumber(j.title) == -4 then
									title=getlocal("ac_ryml_email_title")
								elseif j.title and tonumber(j.title) == -5 then
									title=getlocal("ac_qghd_email_title")
								elseif j.title and tonumber(j.title) == -7 then
									title=getlocal("flk_email_title")
								elseif j.title and tonumber(j.title) == -8 then
									title=getlocal("ac_qhpd_email_title")
								elseif j.title and tonumber(j.title) == -9 then
									title=getlocal("ac_dybjj_email_title")
								elseif j.title and tonumber(j.title) == -10 then
									title=getlocal("ac_jzzz_email_title")
								elseif j.title and tonumber(j.title) == -11 then
									title=getlocal("ac_jtkcd_email_title")
								elseif j.title and tonumber(j.title) == -12 then
									title=getlocal("ac_zzjx_email_title")
								elseif j.title and tonumber(j.title) == -13 then
									title=getlocal("ac_gpsj_email_title")
								elseif j.title and tonumber(j.title) == -14 then
									title=getlocal("ac_mjcs_email_title")
								elseif j.title and tonumber(j.title) == -15 then
									title=getlocal("ac_zzjx2_email_title_v16")
								elseif j.title and tonumber(j.title) == -16 then
									title=getlocal("ac_mrthlb_email_title")
								elseif j.title and tonumber(j.title) == -17 then
									title=getlocal("ac_nqct_email_title")
								elseif j.title and tonumber(j.title) == -18 then
									title=getlocal("ac_ydlb_email_title")
								elseif j.title and tonumber(j.title) == -19 then
									title=getlocal("ac_tjlb_email_title")
								elseif j.title and tonumber(j.title) == -20 then
									title=getlocal("ac_hygd_email_title")
								elseif j.title and tonumber(j.title) == -21 then
									title=getlocal("ac_yfqh_email_title")
								elseif j.title and tonumber(j.title) == -65 then
									title=getlocal("ac_jdgf_email_title")
								elseif j.title and tonumber(j.title) == -22 then
									title=getlocal("ac_dlft_email_title")
								elseif j.title and tonumber(j.title) == -23 then
									title=getlocal("ac_yrj2022_email_title")
								elseif j.title and tonumber(j.title) == -24 then
									title=getlocal("ac_fhjtb_email_title")
								elseif j.title and tonumber(j.title) == -25 then
									title=getlocal("ac_jntt_email_title")
								elseif j.title and tonumber(j.title) == -26 then
									title=getlocal("ac_fqzz_email_title")
								elseif j.title and tonumber(j.title) == -27 then
									title=getlocal("ac_dljj_email_title")
								elseif j.title and tonumber(j.title) == -28 then
									title=getlocal("lldj_email_gift_title")
								elseif j.title and tonumber(j.title) == -29 then
									title=getlocal("ac_cszx_email_title")
								elseif j.title and tonumber(j.title) == -30 then
									title=getlocal("ac_qmqg_email_title")
								elseif j.title and tonumber(j.title) == -31 then
									title=getlocal("ac_nzcx_email_title")
								elseif j.title and tonumber(j.title) == -32 then
									title=getlocal("ac_fymm_email_title")
								elseif j.title and tonumber(j.title) == -33 then
									title=getlocal("ac_jzpy_email_title")
								elseif j.title and tonumber(j.title) == -34 then
									title=getlocal("ac_kjjh_email_title")
								elseif j.title and tonumber(j.title) == -35 then
									title=getlocal("ac_dbzb_email_title")
								elseif j.title and tonumber(j.title) == -36 then
									title=getlocal("ac_sjbzl_email_title")
								elseif j.title and tonumber(j.title) == -37 then
									title=getlocal("ac_yhzc_email_title")
								elseif j.title and tonumber(j.title) == -38 then
									title=getlocal("ac_xnlh_email_title")
								elseif j.title and tonumber(j.title) == -39 then
									title=getlocal("ac_flzb_email_title")
								elseif j.title and tonumber(j.title) == -40 then
									title=getlocal("warTale_zgEmail_title")
								elseif j.title and tonumber(j.title) == -41 then
									title=getlocal("ac_shcj_email_title")
								elseif j.title and tonumber(j.title) == -42 then
									title=getlocal("ac_xycg_email_title")
								elseif j.title and tonumber(j.title) == -43 then
									title=getlocal("seaDrillWar_email_title3")
								elseif j.title and tonumber(j.title) == -44 then
									title=getlocal("ac_ftyx_Email_title")
								elseif j.title and tonumber(j.title) == -45 then
									title=getlocal("ac_jjry_Email_title")
								elseif j.title and tonumber(j.title) == -46 then
									title=getlocal("ac_kxz_Email_title")
								elseif j.title and tonumber(j.title) == -47 then
									title=getlocal("kingBattle_email_title_zhigou")
								elseif j.title and tonumber(j.title) == -48 then
									title=getlocal("sjb_mail_vip_buy_title")
								elseif j.title and tonumber(j.title) == -49 then
									title=getlocal("ac_jyxz_email_title")
								elseif j.title and tonumber(j.title) == -50 then
									title=getlocal("ac_xssh_email_title")
								elseif j.title and tonumber(j.title) == -51 then
									title=getlocal("ship_wk_email_title")
								elseif j.title and tonumber(j.title) == -52 then
									title=getlocal("ship_shwj_email_title")
								elseif j.title and tonumber(j.title) == -53 then
									local titleVer = 1
									if acCzsxyVoApi then
										titleVer = acCzsxyVoApi:getTitleVer()
									end
									title=getlocal("ac_czsxy_email_titlev2",{getlocal("activity_czsxy_title_v"..titleVer)})
								elseif j.title and tonumber(j.title) == -54 then
									title=getlocal("ac_lhgf_email_title")
								elseif j.title and tonumber(j.title) == -55 then
									title=getlocal("tradeWar_email_title")
								elseif j.title and tonumber(j.title) == -56 then
									title=getlocal("ac_lhlj_czlb_email_title")
								elseif j.title and tonumber(j.title) == -57 then
									title=getlocal("ac_lhlj_056_email_title")
								elseif j.title and tonumber(j.title) == -58 then
									title=getlocal("ac_yxzhq_email_title")
								elseif j.title and tonumber(j.title) == -60 then
									title=getlocal("activity_double12_title")
								elseif j.title and j.title~="" and tonumber(j.title) and tonumber(j.title) < -57 then
									title=getlocal("ac_email_pay_title_"..RemoveFirstChar(j.title))
								end
							elseif from=="" or sender==1 then
	                            if (tostring(title)=="31" or tostring(title)=="50") and from and from~="" then
	                            else
	                                from=getlocal("scout_content_system_email")
	                            end
								title=self:getAllianceEmailTitle(title)
							end
							local content=j.content or ""
							local isRead=tonumber(j.isRead) or 0
							local time=tonumber(j.ts)
							local to=tostring(j.to)
							local headlinesData
							local seaWarFlag = false
							local unionDrillFlag = false
							if key=="report" then
								local titleData=j.title
								if allianceDomainVoApi:checkIsDomainWarReport(j)==true then
									seaWarFlag = true
								elseif unionDrillVoApi:checkIsUnionDrillReport(j)==true then
									unionDrillFlag = true
								end
								title,resultValue=self:getAttackTitle(titleData)
								from=getlocal("scout_content_system_email")
								if type(content)=="table" then
									if content.type==2 then
										isRead=1
									end
									self:addReport(content,eid,time)
								end
							else
								if key=="send" then
									isRead=1
									if to=="2" then
										to=getlocal("alliance_scene_all_member")
									end
								end

								if type(content)=="table" then
									if content.headlinesData then
										headlinesData=content.headlinesData
									end
									if content.content then
										content=content.content
									else
										content=""
									end
								end
								if sender == 0 then
									content = G_getMsgByLanguage(content)
									title = G_getMsgByLanguage(title)
								end
							end
							local gift=tonumber(j.gift)
							local reward={}
							local flick={}
							local userParm = {}
							if j.sendermsg then
							   userParm = j.sendermsg
							end
							local worldWarPoint=0
							if gift==3 then -- 世界争霸积分奖励
								if j.item and tonumber(j.item) then
									worldWarPoint=tonumber(j.item)
								end
								title=getlocal("world_war_rank_reward_point_title")
							elseif gift==5 then -- 军团领地资源分配
								title = getlocal("allianceDomain_share_res_title")
								content = getlocal("allianceDomain_share_res_content")
								if j.item and j.item.q then
									reward = FormatItem(j.item.q)
									for idx,resVo in pairs(reward) do
										if idx>1 then
											content = content..","
										end
										content = content..resVo.name.."x"..FormatNumber(resVo.num)
									end

								end
							else
								if gift==6 then -- 军迷狂欢礼包优化 邮件内容后端传
									-- content=getlocal("email_content_str1")
								elseif gift == 8 then
									title = getlocal("activity_baiji_email_title")
								elseif gift==9 then -- 跨服大比拼馈赠奖励
									title = getlocal("serverCompetition_email_title")
									content = getlocal("serverCompetition_email_content",{j.from})
								elseif gift==10 then 
									title = getlocal("ac_wcguess_email_title1")
									content = getlocal("ac_wcguess_email_content1")
								elseif gift==11 then
									content = self:getWC_content(j.title)
									title = getlocal("ac_wcguess_email_title1")
								elseif gift==12 or gift==13 then -- 远洋出征元帅奖励与全服奖励
									title = getlocal("oceanExpedition_email_title"..gift)
									content = getlocal("oceanExpedition_email_content"..gift)
								elseif gift==14 then -- 2018版本双11，返钻邮件
									title = getlocal("ac_double112018_email_title")
									content = ""
								elseif gift==17 then--国土保卫战军团排名奖励
									title = getlocal("invader_email_title1")
									content = ""
								elseif gift==16 then--国土保卫战个人排名奖励
									title = getlocal("invader_email_title2")
									content = ""
								elseif gift==20 or gift==21 or gift==22 or gift==23 then
									title=getlocal("ac_smpm_mail_title"..(gift-19))
									content = ""
								elseif gift == 25 then
									title=getlocal("signTotal_oldSignReward_title")
									content=getlocal("signTotal_oldSignReward_content")
								elseif gift == 27 then
									title=getlocal("ac_bbw_email_title")
								elseif gift == 28 or gift == 29 then
									title=getlocal("peakArena_email_title"..gift)
									content = ""
								elseif gift == 93 then -- 平台战返还钻石
									title=getlocal("platWar_email_gems_title")
									content = getlocal("platWar_email_gems_content")
								elseif gift == 94 then -- 平台战排行奖励
									content = getlocal("platWar_email_rank_content",{title})
									title=getlocal("platWar_email_rank_title")
								elseif gift == 95 then
									title = getlocal("alliance_email_ticket_title")
									content = getlocal("alliance_email_ticket_content")
								elseif gift == 97 then -- 老版本七日登陆关闭补偿邮件
									title = getlocal("gift_mail_title_97")
									content = getlocal("gift_mail_content_97")
								end
								if gift==15 then -- 幸运锦鲤
									title = getlocal("activity_xyjl_email_title")
									content = ""
								elseif gift == 96 then -- 小试牛刀造船掉箱子的奖励邮件
									title = getlocal("gift_mail_title_"..gift)
									if G_isZhCNorZhTW() == false then
										title = getlocal("gift_mail_title_"..gift.."_GE")
									end
									content = ""
								elseif gift == 98 then -- 小试牛刀造船掉箱子的奖励邮件 （活动配置版本是31、32、前端versionb版本是7的时候用这个，其他的版本用96）
									title = getlocal("gift_mail_title_"..gift)
									if G_isZhCNorZhTW() == false then
										title = getlocal("gift_mail_title_"..gift.."_GE")
									end
									content = ""
								elseif gift == 99 then -- 首次加入军团
									title = getlocal("gift_mail_title_"..gift)
									content = ""
								elseif gift == 100 then -- 叛军来袭
									title = getlocal("gift_mail_title")
									-- if j.version == 3 then
									-- 	title = getlocal("activity_pjlx_title")
									-- end
									content = ""
								elseif gift == 101 then -- 叛军来袭
									title = getlocal("gift_mail_title")
									-- if j.version == 3 then
									-- 	title = getlocal("activity_pjlx_title")
									-- end
									content = ""
								elseif gift == 102 or gift == 103 then -- 军团集结奖励
									title, content = armyGatherVoApi:getGahterEmailInfo(gift, title, to)
								elseif gift == 104 then -- 跨服军演
									title = getlocal("crossDrill_mailTitle104")
									local tmpRank = tonumber(j.title)
									local tmpGrade = crossDrillVoApi:getGrade(tmpRank)
									content = getlocal("crossDrill_mailContent104",{crossDrillVoApi:getGradeStr(tmpGrade),tmpRank})
								elseif gift == 105 then -- 战略储备
									title = getlocal("gift_mail_title_"..gift)
									content = ""
								elseif gift == 106 then -- 军团宴会造船奖励邮件
									title = getlocal("giftTitle_ADinner_shipProduct")
									content = ""
								elseif gift == 107 or gift == 108 then -- 107 龙舟竞赛军团排行奖励邮件  108 龙舟竞赛个人排行奖励邮件
									title = getlocal("gift_mail_title_v1_"..gift)
									if j.title then
										local titleArr = Split(j.title, "_")
										local cfgVersion = titleArr and titleArr[2] or 1
										require "luascript/script/config/gameconfig/lzjsCfg"
										if cfgVersion and lzjsCfg["cfg"..cfgVersion] then
											local appearValue = lzjsCfg["cfg"..cfgVersion].version
											if appearValue >= 1 then
												title = getlocal("gift_mail_title_v"..appearValue.."_"..gift)
											end
										end
									end
									content = ""
								elseif gift == 109 then
									title = getlocal("gift_mail_title_109")
									content = ""
								elseif gift == 110 then -- 历练对决
									title = getlocal("lldj_email_title")
									content = ""
								elseif gift == 111 or gift == 112 or gift == 113 then -- 合成争霸奖励邮件
									local verStr = ""
									local cfgVersion = tonumber(j.title)
									require "luascript/script/config/gameconfig/hhjsCfg"
									if cfgVersion and hhjsCfg["cfg"..cfgVersion] then
										local appearValue = hhjsCfg["cfg"..cfgVersion].version
										if appearValue > 1 then
											verStr = "_v"..hhjsCfg["cfg"..cfgVersion].version
										end
									end
									title = getlocal("acHhjs_email_title"..gift..verStr)
								elseif gift == 114 then -- 球赛竞猜
									title = getlocal("qsjc_email_title")
									content = ""
								elseif gift == 115 then -- 联合对抗奖励邮件
									title = getlocal("acLhdk_email_title")
								elseif gift == 116 then -- 雪人大战奖励邮件1
									title = getlocal("ac_xrdz_email_title1")
								elseif gift == 117 then -- 雪人大战奖励邮件2
									title = getlocal("ac_xrdz_email_title2")
								elseif gift == 118 then
									title = getlocal("serverSeaWarTeam_email_title1")
								elseif gift == 119 then
									title = getlocal("serverSeaWarTeam_email_title2")
								elseif gift == 120 then
									title = getlocal("ac_jtzdy_emailTitle120")
								elseif gift == 121 then
									title = getlocal("ac_jtzdy_emailTitle121")
								elseif gift == 122 then
									title = getlocal("seaDrillWar_email_title")
								elseif gift == 123 then
									title = getlocal("seaDrillWar_email_title2")
								elseif gift == 124 then
									title = getlocal("ac_xzzz_emailTitle")
								elseif gift >= 125 and gift <= 128 then
									title = getlocal("ac_jjjg_emailTitle"..gift)
								elseif gift == 129 then
									title = getlocal("ac_zjbp_emailTitle")
								elseif gift == 130 then
									title = getlocal("ac_ftyx_emailTitle")
								elseif gift == 131 then
									title = getlocal("ac_jjry_emailTitle")
								elseif gift == 132 then
									title = getlocal("ac_kxz_dailyRank_emailTitle")
								elseif gift == 133 then
									title = getlocal("ac_kxz_Rank_emailTitle")
								elseif gift == 134 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title1")
								elseif gift == 135 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title2")
								elseif gift == 136 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title3")
								elseif gift == 137 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title4")
								elseif gift == 138 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title5")
								elseif gift == 139 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title6")
								elseif gift == 140 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title7")
								elseif gift == 141 then -- 王者之争奖励邮件
									title = getlocal("kingBattle_email_title8")
								elseif gift == 142 then -- 星外来客排名奖励
									title = getlocal("ac_xwlk_Rank_emailTitle")
								elseif gift == 143 then -- 海底蓝洞奖励邮件
									title = getlocal("blueCave_email_title")
								elseif gift == 160 then -- 佣兵挑战boss伤害奖励
									title = getlocal("ybtz_email_title")
								elseif gift == 161 then -- 佣兵挑战小怪参与集结人的奖励
									title = getlocal("ybtz_email_title2")
								elseif gift == 162 then -- 元宵城堡帮助建造奖励
									title = getlocal("acYxcb_email_title"..(G_isGermony() == true and 2 or 1))
								end
								
								if j.item and type(j.item)=="table" and j.item.q then
									reward=j.item.q
									flick=j.item.f or {}
								end
							end
							local isReward=tonumber(j.isreward)
					        vo:initWithData(eid,sender,from,to,title,content,time,isRead,j.attackData,gift,reward,isReward,flick,userParm,lockState,worldWarPoint,headliensData,seaWarFlag,unionDrillFlag)
					        if resultValue then
					        	vo:setResultValue(resultValue)
					        end
					        table.insert(self[key].mails,vo)
						end
					end
				end
				local function sortAsc(a, b)
					if a and b and a.time and b.time then
						if a.time~=b.time then
							return a.time > b.time
						else
							return a.eid > b.eid
						end
					end
				end
				table.sort(self[key].mails,sortAsc)
			end
			local totalNum=self:getTotalNumByType(etype)
			local mailNum=self:getNumByType(etype)
			self[key].isHas=true
			if mailNum>=totalNum then
				self[key].isHas=false
			end
			if totalNum>self.maxNum[key] then
				self[key].mailNum=self.maxNum[key]
				self[key].isHas=false
			end
			local waitRemoveIndex = self.maxNum[key]+1
			while SizeOfTable(self[key].mails)>self.maxNum[key] do
				local mail = self[key].mails[waitRemoveIndex]
				if mail and (mail.lockState == nil or mail.lockState == 0 or base.lockEmail == 0) then
					table.remove(self[key].mails,waitRemoveIndex)
				end
				waitRemoveIndex = waitRemoveIndex - 1
			end
		end
		--[[
		if self:getRefreshFlag(etype)~=0 then
			self:setRefreshFlag(etype,0)
		end
		]]

	end
end

function emailVoApi:getFlag(type)
	local flag=-1
	if type==1 then
		flag=self.receive.flag
	elseif type==2 then
		flag=self.report.flag
	elseif type==3 then
		flag=self.send.flag
	end
	return flag
end
function emailVoApi:setFlag(type,flag)
	if type==1 then
		self.receive.flag=flag
	elseif type==2 then
		self.report.flag=flag
	elseif type==3 then
		self.send.flag=flag
	end
end
--[[
function emailVoApi:setRefreshFlag(type,flag)
	if self.refreshFlag==nil then
		self.refreshFlag={}
	end
	self.refreshFlag["t"..type]=flag
end
function emailVoApi:getRefreshFlag(type)
	if self.refreshFlag==nil then
		self.refreshFlag={}
	end
	return self.refreshFlag["t"..type]
end
function emailVoApi:setPage(type,page)
	local emailData={self.receive,self.report,self.send}
	emailData[type].page=page
end
function emailVoApi:getPage(type)
	local emails=self:getDataByType(type)
	return emails.page
end
]]
function emailVoApi:getDataByType(type)
	if type==1 then
		return self.receive
	elseif type==2 then
		return self.report
	elseif type==3 then
		return self.send
	end
end
function emailVoApi:getEmailsByType(type)
	if type==1 then
		if self.receive.mails==nil then
			self.receive.mails={}
		end
		return self.receive.mails
	elseif type==2 then
		if self.report.mails==nil then
			self.report.mails={}
		end
		return self.report.mails
	elseif type==3 then
		if self.send.mails==nil then
			self.send.mails={}
		end
		return self.send.mails
	end
end
function emailVoApi:getEmailByEid(type,eid)
	local emails=self:getEmailsByType(type)
	for k,v in pairs(emails) do
        if tostring(eid)==tostring(v.eid) then
			return v
		end
	end
	return {}
end
function emailVoApi:getMinAndMaxEid(type)
	local mineid,maxeid=0,0
	local emails=self:getEmailsByType(type)
	local num=emailVoApi:getNumByType(type)
	if emails~=nil and SizeOfTable(emails)~=0 then
		mineid,maxeid=emails[num].eid,emails[1].eid
	end
	return mineid,maxeid
end

function emailVoApi:getTotalNumByType(type)
	local data=self:getDataByType(type)
	local num=0
	if data then
		num=tonumber(data.mailNum or 0 )
	end
	if type==1 and self.blackListNum then
		num = num - self.blackListNum
		if num<0 then
			num = 0
		end
	end
	return num
end
function emailVoApi:getNumByType(type)
	local emails=self:getEmailsByType(type)
	local num=0
	if emails then
		num=SizeOfTable(emails)
	end
	return num
end

function emailVoApi:getNotReadNumByType(type)
	local num=0
	local emails=self:getEmailsByType(type)
	for k,v in pairs(emails) do
        if v.isRead==0 then
			num=num+1
		end
	end
	return num
end


function emailVoApi:formatUnread(data)
	if data~=nil then
		--[[
		if type(data)=="string" or type(data)=="num" then
			self.unreadNum=tonumber(data)
		else
		]]
			self:clearUnreadData()
			for i=1,3 do
				local num=data[tostring(i)]
				if num~=nil then
					self.unreadData[i]=tonumber(num) or 0
				else
					self.unreadData[i]=0
				end
			end
			--end
	end
end
function emailVoApi:getHasUnread(type)
	local num=0
	if self.unreadData then
		if type~=nil then
			if self.unreadData[type] then
				num=self.unreadData[type]
			end
		else
			for k,v in pairs(self.unreadData) do
				num=num+v
			end
		end
	end

	-- 减去黑名单的邮件数量
	if self.blackListNum then
		num = num - self.blackListNum
		if num<0 then
			num = 0
		end
	end
	--num=self.unreadNum
	--[[
	if num>0 then
		return true
	else
		return false
	end
	]]
	return num
end
function emailVoApi:setHasUnread(type,num)
	if self.unreadData then
		if self.unreadData[type] then
			if num then
				self.unreadData[type]=num
			else
				self.unreadData[type]=self.unreadData[type]-1
				if self.unreadData[type]<0 then
					self.unreadData[type]=0
				end
			end
		end
	end
	--[[
	if self.unreadNum>0 then
		self.unreadNum=self.unreadNum-1
	end
	]]
end

function emailVoApi:getTimeStr(time)
	--[[tab=os.date("*t",time)
	--获得time时间table，有year,month,day,hour,min,sec等元素。
	local function format(num)
		if num<10 then
			return "0" .. num
		else
			return num
		end
	end
	local date=getlocal("email_time",{format(tab.month),format(tab.day),format(tab.hour),format(tab.min)})--]]
    
    local date = G_getDataTimeStr(time)
	return date
end

--title 1.成功申请军团 2.申请被拒绝 3.加入军团 4.被踢出军团 5.团长已转让 6.军团职务变更 7.军团职务变更
function emailVoApi:getAllianceEmailTitle(title)
	local titleStr=title
	if title and title~="" and armyGatherVoApi:checkCanGather(tonumber(titleStr)) == false then
        local tData=Split(title,"=")
        if tData then
            local titleType=tData[1]
            local parms={}
            for k,v in pairs(tData) do
                if k>=2 then
                    table.insert(parms,v)
                end
            end
            titleStr=getlocal("alliance_email_title"..titleType,parms)
        elseif tonumber(title) then
            local titleType=tonumber(title)
            --if titleType>=1 and titleType<=4 then
                titleStr=getlocal("alliance_email_title"..title)
            --end

			if titleType == 143 and G_isGermony() == true then -- 鱼跃龙门排行奖励邮件
				titleStr=getlocal("alliance_email_title"..title.."_DE")
			end
        end
	end
	return titleStr
end
-- content={type=1,aName="aName",cName="cName",role=0,1,2}
-- type 1.成功申请军团 2.申请被拒绝 3.加入军团 4.被踢出军团 5.团长已转让 6.军团职务变更 7.军团职务变更 9.军团战报名成功 10.军团战大获全胜 11.军团战不幸战败
-- aName:公会名称 
-- cName:团长名字
function emailVoApi:formatAllianceContent(content,allData)
	local contentStr=content
	if content and type(content)=="table" then
		local cType=tonumber(content.type)
		if cType then
			local paramData={}
			local contentKey=""
			if cType==1 or cType==2 or cType==3 then
				paramData={content.aName}
				if chapterTaskVoApi then
					chapterTaskVoApi:addTaskProgressByType("jq11")
				end
			elseif cType==4 then
                local roleStr=getlocal("alliance_role"..(content.role or 2))
                paramData={roleStr,content.cName,content.aName}
                if chapterTaskVoApi then
	                chapterTaskVoApi:addTaskProgressByType("jq11")
	            end
            elseif cType==5 then
				paramData={content.cName,content.aName}
			elseif cType==6 or cType==7 then
				local roleStr=getlocal("alliance_role"..(content.role or 0))
				paramData={content.cName,roleStr}
            elseif cType==8 then--7天不登陆弹劾
                local roleStr=getlocal("alliance_role"..(content.role or 0))
				paramData={content.bName,content.cName,content.aName,roleStr}
			elseif cType==9 then
				local pos=content.pos or ""
				local redname=content.redname or ""
				local bluename=content.bluename or ""
				local opents=content.opents or {}
				local startTs=opents.st or 0
				local endTs=opents.et or 0
				local position=content.position or 1
				local posStr=""
				local alliancewarnew=content.alliancewarnew
				if alliancewarnew and alliancewarnew==1 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[position] and allianceWar2Cfg.city[position].name then
					posStr=getlocal(allianceWar2Cfg.city[position].name)
				else
					posStr=getlocal("allianceWar_cityName_"..position)
				end
				local timeStr=G_chatTime(startTs)
				local allianceName=""
				if pos and pos=="red" then
					allianceName=bluename
				else
					allianceName=redname
				end
				if allianceName==nil or allianceName=="" then
					paramData={timeStr,posStr}
					contentKey="alliance_email_content9_1"
				else
					paramData={timeStr,allianceName,posStr}
				end
			elseif cType==10 then
				local endTs=content.et or 0
				local time=G_getWeeTs(endTs)
				--local timeTab = os.date("*t",time)
				--local timeStr = getlocal("activity_equipSearch_data",{timeTab.month,timeTab.day})
                local timeStr = G_getDataTimeStr(time,false,true)
				local posId=content.posId or 1
				local posStr=""
				local alliancewarnew=content.alliancewarnew
				if alliancewarnew and alliancewarnew==1 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[posId] and allianceWar2Cfg.city[posId].name then
					posStr=getlocal(allianceWar2Cfg.city[posId].name)
				else
					posStr=getlocal("allianceWar_cityName_"..posId)
				end
				if content.eName and content.eName~="" then
					paramData={content.aName,timeStr,content.eName,posStr}
				else
					paramData={content.aName,timeStr,posStr}
					contentKey="alliance_email_content10_1"
				end
			elseif cType==11 then
				local endTs=content.et or 0
				local time=G_getWeeTs(endTs)
				--local timeTab = os.date("*t",time)
				--local timeStr = getlocal("activity_equipSearch_data",{timeTab.month,timeTab.day})
                local timeStr = G_getDataTimeStr(time,false,true)
				local posId=content.posId or 1
				local posStr=""
				local alliancewarnew=content.alliancewarnew
				if alliancewarnew and alliancewarnew==1 and allianceWar2Cfg and allianceWar2Cfg.city and allianceWar2Cfg.city[posId] and allianceWar2Cfg.city[posId].name then
					posStr=getlocal(allianceWar2Cfg.city[posId].name)
				else
					posStr=getlocal("allianceWar_cityName_"..posId)
				end
				paramData={content.aName,timeStr,content.eName,posStr}
			elseif cType==12 then
				local reward=content.reward or {}
				local rewardTab=FormatItem(reward,nil,true)
				paramData={rewardTab[1].name}
			elseif cType==13 then
				local buildLevel=content.blevel or 0
				local playerLevel=content.plevel or 0
				local reward=content.reward or {}
				local rewardTab=FormatItem(reward,nil,true)
				paramData={buildLevel,playerLevel,rewardTab[1].name,rewardTab[2].name}
            elseif cType==14 then
				local name=content.nickname or ""
				local posX=content.x or 0
				local posY=content.y or 0
				paramData={name,posX,posY}
			elseif cType==15 then
				local time=content.ts or 0
				local timeStr=G_getDataTimeStr(time,true,true)
				paramData={timeStr}
			elseif cType==16 or cType==17 or cType==18 or cType==22 or cType==23 or cType==24  then
				local name=content.name or ""
				paramData={name}
			elseif cType==19 or cType==21 then
				local name=playerVoApi:getPlayerName()
				local aName=content.aName or ""
				paramData={name,aName}
			elseif cType==20 then
				local name=playerVoApi:getPlayerName()
				local aName=content.aName or ""
				local hName=content.hName or ""
				paramData={name,aName,hName}
			elseif cType==25 then
				local rank=content.rank or 0
				paramData={rank}
			elseif cType==27 then
				local startWeekDay=localWarCfg.prepareTime
				local weekDay=startWeekDay+localWarCfg.battleTime
				local weekDayStr=G_weekDayStr(weekDay)
				local battleSt=localWarCfg.startWarTime[1]..":"..localWarCfg.startWarTime[2]
				paramData={weekDayStr,battleSt}
			elseif cType==28 or cType==29 then
				local name=content.name or ""
				local aname=content.aname or ""
				local jobid=content.job or 0
				if jobid and jobid>0 and localWarCfg.jobs and localWarCfg.jobs[jobid] then
					if jobid==10 then
						paramData={aname}
						local buffCfg=localWarCfg.jobs[jobid].buff
						for k,v in pairs(buffCfg) do
							if v and localWarCfg.buff[v] then
								local buffValue=0
								if v==10 then
									buffValue=localWarCfg.buff[v].value
								else
									buffValue=localWarCfg.buff[v].value*100
								end
								table.insert(paramData,buffValue)
							end
						end
					else
						local jobStr=""
						if jobid and jobid>0 and localWarCfg.jobs[jobid] then
							local title=localWarCfg.jobs[jobid].title
							jobStr=getlocal(title)
						end
						paramData={name,jobStr}
					end
				end
			elseif cType==31 then
				local name=content.name or 0
				paramData={name}
			elseif cType==32 then
				local rank=content.rank
				paramData={rank}
			elseif cType==33 then
				local dayNum=0
				if localWarCfg and localWarCfg.buffTime then
					dayNum=localWarCfg.buffTime
				end
				paramData={dayNum}
			elseif cType==42 then
				local startTime=content.st or 0
				local timeStr=G_getDateStr(startTime,true,true)
				paramData={timeStr}
			elseif cType==50 then
				local giftCount = 0
				-- 解析道具
				if allData.item and allData.item.q then
					local reward = FormatItem(allData.item.q)
					-- 获取数量
					if reward[1] and reward[1].num then
						giftCount = tonumber(reward[1].num)
					end
				end
				paramData = {giftCount}
			elseif cType==76 or cType==77 or cType==78 then -- 基地打飞
				if content.attacker and content.oldPos and content.newPos then
					paramData = {content.attacker,content.oldPos[1],content.oldPos[2],content.newPos[1],content.newPos[2]}
				end
			elseif cType>=80 and cType<=85 then -- 远洋出征邮件
				if cType==84 then
					paramData = {content.cname,getlocal("oceanExpedition_member_team_"..content.tid)}
				elseif cType==85 then
					local buffTb = {}
					for k,v in pairs(oceanExpeditionCfg.winnerBuff) do
				        local valueStr = "+"..(v*100).."%%"
				        table.insert(buffTb,valueStr)
				    end
					paramData = {content.master or "",buffTb[1],buffTb[2],buffTb[3],buffTb[4]}
				else
					paramData = {content.name,GetServerNameByID(content.zid),content.mname or ""}
				end
			elseif cType==87 then
				local diffStr = getlocal("unionDrill_diff"..content.lv)
				local resultStr = nil
				if content.win==1 then
					resultStr = getlocal("championshipWar_success_str")
				else
					resultStr = getlocal("oceanExpedition_battle_result_2")
				end
				local scoreStr = ""
				if content.score and content.score>0 then
					scoreStr = getlocal("alliance_email_content87_1",{content.score, content.score1 or 0})
				end
				paramData = {diffStr,resultStr,scoreStr}
			elseif cType==88 then -- 巅峰竞技场
				paramData = {peakArenaVoApi:getGradeStr(content.grade),content.score}
			elseif cType==89 then -- 巅峰竞技场
				paramData = {peakArenaVoApi:getGradeStr(content.grade),content.rank,content.score}
			elseif cType==90 or cType==91 then
				paramData = {getlocal("city_info_coordinate_style",content.targetid)}
			elseif cType==93 then
				local paramStr = ""
				if content.rwd then
					for k,v in pairs(content.rwd) do
						if SizeOfTable(v)>0 then
							local rewardStr = ""
							local rwdTmp = FormatItem(v)
							local rwdNum = #rwdTmp
							for kk,vv in pairs(rwdTmp) do
								rewardStr = rewardStr..vv.name.." x"..FormatNumber(vv.num)
								if kk~=rwdNum then
									rewardStr = rewardStr..getlocal("alliance_join_condition_and")
								else
									rewardStr = rewardStr
								end
							end
							paramStr = paramStr..getlocal("alliance_email_content93_"..k,{rewardStr})
						end
					end
				end
				paramData = {paramStr}
			elseif cType==95 then -- 死斗进攻失败的提示邮件
				local mailContentStr = ""
				if content.failReason then
					local failReason = content.failReason
					if failReason == 1 then
						local averagePower = planeZjgxVoApi:getNewSkillCfg("s20LowPower")
						mailContentStr = getlocal("plane_skill_mailContent_attackFail"..failReason, {FormatNumber(averagePower)})
					elseif failReason == 4 then
						local attNum = 1 -- 使用一次最多只能生效一次
						mailContentStr = getlocal("plane_skill_mailContent_attackFail"..failReason, {attNum})
					else
						mailContentStr = getlocal("plane_skill_mailContent_attackFail"..failReason)
					end
				end
				return mailContentStr
			elseif cType==100 then
				local joinType = tonumber(content.jointype)
				if joinType==1 then
					joinType=getlocal("world_war_sub_title12")
				else
					joinType=getlocal("world_war_sub_title13")
				end
				local rank = content.ranking or 0
				rank = rank + 1   -- 排名从0开始
				paramData={joinType,rank}
			elseif cType == 143 then -- 鱼跃龙门排行奖励邮件
				local rankTitleTb={getlocal("ac_bbw_rank1"), getlocal("ac_bbw_rank2"), getlocal("ac_bbw_rank3"), getlocal("ac_bbw_rank4"), getlocal("ac_ftyx_lottery_record_reward_num4"), getlocal("ac_ftyx_lottery_record_reward_num5"),getlocal("acYylm_commonReward")}
				if content.r then
					local rankNum = tonumber(content.r)
					paramData={rankTitleTb[rankNum] or ""}
				end
				if G_isGermony() == true then
					contentKey = "alliance_email_content"..cType.."_DE"
				end
			elseif cType == 150 then
				if content.info then
					paramData={content.info.lv, content.info.point}
				end
			elseif cType >= 151 and cType <= 153 then
				if content.r then
					paramData={content.r}
				end
			elseif cType == 155 then
				if content.rank then
					paramData={content.rank}
				end
			elseif cType == 156 then
				if content.r then
					paramData={content.r}
				end
			elseif cType == 157 then
				if content.r then
					paramData={content.r}
				end
            elseif cType == 163 then
				if content.plvl then
                    if poseidonVoApi then
                        local cfg = poseidonVoApi:getSkillCfg("s505",content.plvl)
					    paramData={getlocal("property_"..cfg.vl[2]),cfg.vl[1] * 100 ,cfg.et / 3600}
                    end
				end
			end
			if contentKey and contentKey~="" then
				contentStr=getlocal(contentKey,paramData)
			else
				contentStr=getlocal("alliance_email_content"..cType,paramData)
			end
		end
	end
	return contentStr
end
--titleData 1-2-attackerName-defenderName attackerName判断自己是否是攻击者
function emailVoApi:getAttackTitle(titleData)
	local titleStr=""
	local resultValue--战斗结果（1进攻成功、2进攻失败、3防守成功、4防守失败）
	if titleData~=nil then
		local tData=Split(titleData,"-")
		local reportType,islandType=tonumber(tData[1]),tonumber(tData[2])
		if armyGatherVoApi:checkCanGather(islandType) == true then
			local target=armyGatherVoApi:getLandName(islandType)
			titleStr=getlocal("fight_content_fight_title")..getlocal("email_figth_title1",{target})
			if tonumber(tData[7]) == 1 then
				resultValue = 1
			elseif tonumber(tData[7]) == 0 then
				resultValue = 2
			end
			return titleStr,resultValue 
		elseif islandType==7 and reportType<3 then
			local rebelLv,rebelID=1,1
			if tData[4] then
				local rebelData=Split(tData[4],",")
				if rebelData then
					rebelLv,rebelID=tonumber(rebelData[1]) or 1,tonumber(rebelData[2]) or 1
				end
			end
			if base.reportOptimizeSwitch == 1 and tData[7] and tonumber(tData[7]) then
				if tonumber(tData[7]) == 1 then
					resultValue = 1
				elseif tonumber(tData[7]) == 0 then
					resultValue = 2
				end
			end

			local target=G_getIslandName(islandType,nil,rebelLv,rebelID)
			if reportType==1 then
				titleStr=getlocal("fight_content_fight_title")..getlocal("email_figth_title1",{target})
			elseif reportType==2 then
				titleStr=getlocal("scout_content_scout_title")..getlocal("email_scout_title",{target})
			end
			do 
			    return titleStr,resultValue 
		    end
		elseif islandType == 8 and reportType==1 then
			local pointLv,pointColor = 1,1
			if tData[4] then
				local heroTrialData=Split(tData[4],",")
				if heroTrialData then
					pointLv,pointColor=tonumber(heroTrialData[1]) or 1,tonumber(heroTrialData[2]) or 1
				end
			end
			if base.reportOptimizeSwitch == 1 and tData[7] and tonumber(tData[7]) then
				if tonumber(tData[7]) == 1 then
					resultValue = 1
				elseif tonumber(tData[7]) == 0 then
					resultValue = 2
				end
			end
			local target=G_getIslandName(islandType,nil,pointLv)
			titleStr=getlocal("fight_content_fight_title")..getlocal("email_figth_title1",{target})
			do 
			    return titleStr,resultValue
			end
		end
		local attackerName=""
		local defenderName=""
		local attackerID = nil
		local defenderID = nil
		local isAttacker=false
		if reportType~=2 then
			if tData[3] and tostring(tData[3]) then
				attackerName=tostring(tData[3])
				string.gsub(attackerName,"-","—")
			end
			if tData[4] and tostring(tData[4]) then
				defenderName=tostring(tData[4])
				string.gsub(defenderName,"-","—")
			end
			if tData[5] and tonumber(tData[5]) then
				attackerID=tonumber(tData[5])
			end
			if tData[6] and tonumber(tData[6]) then
				defenderID=tonumber(tData[6])
			end		
			local selfName=playerVoApi:getPlayerName()
			selfName=string.gsub(selfName,"-","—")
	        local selfID = playerVoApi:getUid()
	        if attackerID or defenderID then
				if selfID == attackerID or selfID == defenderID then
		            if selfID == attackerID then
		           	  isAttacker = true
		           	  attackerName = selfName
		           	else
		           		defenderName = selfName
		           	end
				end
			else
				local lenNum=string.len(titleData)
				--特殊符号需转义
				local formatName=string.gsub(selfName,"[^%w]",function(s) return "%"..tostring(s) end)
				local startIdx,endIdx=string.find(titleData,formatName)
				if startIdx~=nil and endIdx~=nil and (selfName==attackerName or selfName==defenderName) then
					if startIdx==5 and selfName~=defenderName then
						isAttacker=true
						attackerName=selfName
						if lenNum>=endIdx+2 then
							if string.sub(titleData,endIdx+2)~=nil and string.sub(titleData,endIdx+2)~="" then
								defenderName=string.sub(titleData,endIdx+2)
							end
						end
					else
						defenderName=selfName
						if string.sub(titleData,5,startIdx-2)~=nil and string.sub(titleData,5,startIdx-2)~="" then
							attackerName=string.sub(titleData,5,startIdx-2)
						end
					end
				end
			end
			if islandType==10 and reportType==1 then
				if isAttacker==true then
					attackerName = unionDrillVoApi:getNpcName(attackerID,attackerName)
					defenderName = unionDrillVoApi:getNpcName("n"..defenderID,defenderName)
				else
					attackerName = unionDrillVoApi:getNpcName("n"..attackerID,attackerName)
					defenderName = unionDrillVoApi:getNpcName(defenderID,defenderName)
				end
			end
		end
		local target=""
		if reportType==1 then
			local isDeadFight = tData[8] and tonumber(tData[8]) or 0
			if isAttacker==true then
				if islandType==9 or islandType==10 then
					target = defenderName
				elseif islandType==100 then
					target = getlocal("invader_enemyName")
				elseif islandType==G_landType_alienMoster then
					target = alienMonsterVoApi:getMonsterNameStr(nil,tData[4])
				elseif islandType==G_landType_infoStation_t1 or islandType==G_landType_infoStation_t2 or islandType==G_landType_infoStation_t3 or islandType==G_landType_infoStation_t4 then
					target = infoStationVoApi:getMapNpcName(islandType)
				elseif islandType==G_landType_acYlc_t1 or islandType==G_landType_acYlc_t2 or islandType==G_landType_acYlc_t3 then
					target = acYlcVoApi:getMapNpcName(islandType)
				else
	                target=G_getIslandName(islandType,defenderName)
                end
				titleStr=getlocal("fight_content_fight_title")..getlocal("email_figth_title1",{target})
				if isDeadFight == 1 then
					titleStr=getlocal("plane_skill_reportTitle_deathFight")..getlocal("email_figth_title1",{target})
				end
			else
				target=attackerName
				titleStr=getlocal("fight_content_fight_title")..getlocal("email_figth_title2",{target})
				if isDeadFight == 1 then
					titleStr=getlocal("plane_skill_reportTitle_deathFight")..getlocal("email_figth_title2",{target})
				end
			end
            
			if base.reportOptimizeSwitch == 1 and tData[7] and tonumber(tData[7]) then
				if tonumber(tData[7]) == 1 then--成功
					if isAttacker == true then
						resultValue = 1
					else
						resultValue = 4
					end
				elseif tonumber(tData[7]) == 0 then--失败
                    if isAttacker == true then
                    	resultValue = 2
					else
						resultValue = 3
					end
				end
			end
		elseif reportType==2 then
			if islandType==9 then
				defenderName = tData[3]
				target=G_getIslandName(islandType,defenderName,nil,nil,nil,tData[4])
			elseif islandType==10 then -- 联合军演侦查报告
				nameId = tonumber(tData[4])
				npcKey = tData[5] 
				target = unionDrillVoApi:getNpcName(npcKey,nameId)
			else
				defenderName = tData[4]
				target=G_getIslandName(islandType,defenderName)
			end
			titleStr=getlocal("scout_content_scout_title")..getlocal("email_scout_title",{target})
		elseif reportType==4 then
			titleStr=getlocal("gather_report_title")
		elseif reportType==3 then
			titleStr=getlocal("fight_content_return_title")
		elseif reportType==5 then
			target=attackerName
			titleStr=getlocal("search_base_report_title",{target})
		elseif reportType==6 then
			target=attackerName
			titleStr=getlocal("search_fleet_report_title",{target})
		elseif reportType==9 then
			titleStr=getlocal("hitfly_email_title1")
		elseif reportType==10 then
			titleStr=getlocal("hitfly_email_title2")
		end
	end
	return titleStr,resultValue
end

function emailVoApi:setIsRead(type,eid)
	local emailData={self.receive.mails,self.report.mails,self.send.mails}
	for k,v in pairs(emailData[type]) do
	    if tostring(eid)==tostring(v.eid) then
			if v.isRead==0 then
				v.isRead=1
				self:setHasUnread(type)
			end
		end
	end
end

function emailVoApi:setChangeLockState(eid)
	for k,v in pairs(self.report.mails) do
	    if tostring(eid)==tostring(v.eid) then
			if v.lockState == 0 then
				v.lockState = 1
				playerVoApi:addLockReportNum()
			elseif v.lockState == 1 then
				v.lockState = 0
				playerVoApi:reduceLockReportNum()
			end
			self:setFlag(2,0)-- 刷新邮件列表
		end
	end
end

function emailVoApi:deleteByType(type)
	if type==1 then
        for k,v in pairs(self.receive.mails) do
			--[[
			if v.isRead==0 then
				self:setHasUnread(type)
			end
			]]
            self.receive.mails[k]=nil
        end
        self.receive.mails=nil
        self.receive.mails={}
		self.receive.mailNum=0
		self.receive.isHas=false
		self:setHasUnread(1,0)
	-- elseif type==2 then
 --        for k,v in pairs(self.report.mails) do
	-- 		--[[
	-- 		if v.isRead==0 then
	-- 			self:setHasUnread(type)
	-- 		end
	-- 		]]
 --            self.report.mails[k]=nil
 --        end
 --        self.report.mails=nil
	-- 	self.report.mails={}
	-- 	self.report.mailNum=0
	-- 	self.report.isHas=false
 --        reportVoApi:deleteAll()
	-- 	self:setHasUnread(2,0)
    elseif type == 2 then
    	local mailsClone = {}
    	for k,v in pairs(self.report.mails) do
    		if v.lockState == 1 and base.lockEmail == 1 then
				table.insert(mailsClone,v)
			else
				self.report.mailNum=self.report.mailNum-1
				reportVoApi:deleteReport(v.eid)
    		end	
    	end
    	self.report.mails = mailsClone
    	-- self.report.isHas=false-- 没有多余的了
		self:setHasUnread(2,0)
	elseif type==3 then
        for k,v in pairs(self.send.mails) do
			--[[
			if v.isRead==0 then
				self:setHasUnread(type)
			end
			]]
            self.send.mails[k]=nil
        end
        self.send.mails=nil
		self.send.mails={}
		self.send.mailNum=0
		self.send.isHas=false
		self:setHasUnread(3,0)
	end
end

function emailVoApi:deleteByEid(type,eid)
	local emailData={self.receive,self.report,self.send}
	for k,v in pairs(emailData[type].mails) do
	    if tostring(eid)==tostring(v.eid) then
			--emailData[type][k]=nil
			table.remove(emailData[type].mails,k)
			emailData[type].mailNum=emailData[type].mailNum-1
		end
		--[[
		local function sortAsc(a, b)
			if a.time and b.time then
				return a.time > b.time
			end
		end
		table.sort(emailData[type].mails,sortAsc)
		]]
		--self:setRefreshFlag(type,0)
		self:setFlag(type,0)
	end
	if type==2 then
	    reportVoApi:deleteReport(eid)
	end
end

function emailVoApi:addEmail(mailType,data)
	if data==nil then
		do return end
	end
    if SizeOfTable(data)==0 then
        do return end
    end
	local emailData={self.receive,self.report,self.send}
	require "luascript/script/game/gamemodel/email/emailVo"
    for k,v in pairs(data) do
		if v then
		    local vo = emailVo:new()
			local sender=tonumber(v.sender) or 1
			local from=v.from or getlocal("scout_content_system_email")
			local title=v.title or ""
			local resultValue
			if sender==0 then
				from=getlocal("scout_content_system_email")
			elseif from=="" or sender==1 then
				from=getlocal("scout_content_system_email")
				title=self:getAllianceEmailTitle(title)
			end

			if v.gift and v.gift == 8 then
				title = getlocal("activity_baiji_email_title")
			end

			--锁定状态
			local lockState = 0
			if v.mlock then
				lockState = tonumber(v.mlock)
		    end
			local content=v.content or ""
			local isRead=tonumber(v.isRead) or 0
			local eid=tonumber(v.eid)
			local time=tonumber(v.ts)
			local to=tostring(v.to)
			local headlinesData,buyGold,buyGold2,buyGold3,buyGold4,buyGold5,buyGold7,buyGold8,buyGold9,buyGold10,buyGold11,buyGold12,buyGold13,buyGold14,buyGold15,buyGold15Q,buyGold16,buyGold17,buyGold18, buyGold19, buyGold20,hygdZgmatch, buyGold21, buyGold22, buyGold23, buyGold24, buyGold25, buyGold26, buyGold27, buyGold28, buyGold29,buyGold30,buyGold31,buyGold32,buyGold33,buyGold34,buyGold35,buyGold36,buyGold37,buyGold38,buyGold39,buyGold40,buyGold41,dljjIdx,cszxIdx,vipPoint, addGold
			local buyGold40, zzzjGiftIdx, buyGold42,buyGold43,buyGold44,buyGold45,buyGold46,buyGold47,buyGold48,buyGold49,buyGold50,buyGold51,buyGold52,buyGold53,buyGold54,buyGold55,buyGold56,buyGold57,buyGold58,buyGold60,buyGold9999
			local isMrthlbBatchBought, vipPointGetNum, mrthlbCfgVersion
			local zzjx2CfgVersion
			local groupIndex = 1
			if mailType==2 then
				local titleData=v.title
				title,resultValue=self:getAttackTitle(titleData)
				from=getlocal("scout_content_system_email")
				if type(content)=="table" then
					if content.type==2 then
						isRead=1
					end
					self:addReport(content,eid,time)
				end
			else
				if mailType==3 then
					isRead=1
					if to=="2" then
						to=getlocal("alliance_scene_all_member")
					end
				end
				if type(content)=="table" then
					if content.headlinesData then
						headlinesData=content.headlinesData
					end
					if content.gold then
						buyGold=tonumber(content.gold)
					end
					if content.gold2 then
						buyGold2=tonumber(content.gold2)
					end
					if content.gold3 then
						buyGold3=tonumber(content.gold3)
					end
					if content.gold4 then
						buyGold4=tonumber(content.gold4)
					end
					if content.gold5 then
						buyGold5=tonumber(content.gold5)
					end
					if content.gold7 then
						buyGold7=tonumber(content.gold7)
					end
					if content.gold8 then
						buyGold8=tonumber(content.gold8)
					end
					if content.gold9 then
						buyGold9=tonumber(content.gold9)
					end
					if content.gold10 then
						buyGold10=tonumber(content.gold10)
					end
					if content.gold11 then
						buyGold11=tonumber(content.gold11)
					end
					if content.gold12 then
						buyGold12=tonumber(content.gold12)
					end
					if content.gold13 then
						buyGold13=tonumber(content.gold13)
						if content.page then
							groupIndex=content.page
						end
					end
					if content.gold14 then
						buyGold14=tonumber(content.gold14)
					end
					if content.gold15 then
						buyGold15=tonumber(content.gold15)
						if content.q and content.q == true then
							buyGold15Q = true
						end
						if content.cfg then
							zzjx2CfgVersion = content.cfg
						end
					end
					if content.gold16 then
						buyGold16=tonumber(content.gold16)
						isMrthlbBatchBought=content.lb999
						vipPointGetNum=content.vp
						mrthlbCfgVersion=content.cfg
					end
					if content.gold17 then
						buyGold17=tonumber(content.gold17)
					end
					if content.gold18 then
						buyGold18=tonumber(content.gold18)
					end
					if content.gold19 then
						buyGold19=tonumber(content.gold19)
					end
					if content.gold20 then
						buyGold20=tonumber(content.gold20)
						hygdZgmatch=tonumber(content.index)
					end

					if content.gold23 then
						buyGold23=tonumber(content.gold23)
					end

					if content.gold27 then
						buyGold27 = tonumber(content.gold27)
						dljjIdx = content.index
					end
					if content.gold29 then
						buyGold29 = tonumber(content.gold29)
						cszxIdx = content.index
					end
					if content.gold30 then
						buyGold30 = tonumber(content.gold30)
					end
					if content.gold31 then
						buyGold31 = tonumber(content.gold31)
					end

					if content.gold32 then
						buyGold32 = tonumber(content.gold32)
					end
					if content.gold33 then
						buyGold33 = tonumber(content.gold33)
						vipPoint = tonumber(content.vippoint)
					end

					if content.gold34 then
						buyGold34 = tonumber(content.gold34)
					end

					if content.gold35 then
						buyGold35 = tonumber(content.gold35)
					end

					if content.gold36 then
						buyGold36 = tonumber(content.gold36)
					end
					
					if content.gold37 then
						buyGold37 = tonumber(content.gold37)
					end

					if content.gold38 then
						buyGold38 = tonumber(content.gold38)
					end

					if content.gold39 then
						buyGold39 = tonumber(content.gold39)
					end

					if content.gold40 then
						buyGold40 = tonumber(content.gold40)
						if content.index then
							zzzjGiftIdx = content.index
						end
					end

					if content.gold41 then
						buyGold41 = tonumber(content.gold41)
					end

					if content.gold42 then
						buyGold42 = tonumber(content.gold42)
					end

					if content.gold43 then
						buyGold43 = tonumber(content.gold43)
					end

					if content.gold44 then
						buyGold44 = tonumber(content.gold44)
					end

					if content.gold45 then
						buyGold45 = tonumber(content.gold45)
					end

					if content.gold46 then
						buyGold46 = tonumber(content.gold46)
					end

					if content.gold47 then
						buyGold47 = tonumber(content.gold47)
					end
					if content.gold48 and content.index then
						buyGold48 = tonumber(content.index)
					end

					if content.gold49 then
						buyGold49 = tonumber(content.gold49)
					end

					if content.gold50 then
						buyGold50 = tonumber(content.gold50)
					end

					if content.gold51 then
						buyGold51 = tonumber(content.gold51)
					end

					if content.gold52 then
						buyGold52 = tonumber(content.gold52)
					end

					if content.gold53 then
						buyGold53 = tonumber(content.gold53)
					end

					if content.gold54 then
						buyGold54 = tonumber(content.gold54)
					end
					if content.gold55 then
						buyGold55 = tonumber(content.gold55)
					end

					if content.gold60 then
						buyGold60 = tonumber(content.gold60)
					end

					if content.gold56 then
						buyGold56 = tonumber(content.gold56)
					end

					if content.gold57 then
						buyGold57 = tonumber(content.gold57)
					end
					if content.gold58 then
						buyGold58 = tonumber(content.gold58)
					end
					if content.gold9999 then
						buyGold9999 = tonumber(content.gold9999)
					end

					if content.add then
						addGold=tonumber(content.add)
					end
					
					if content.content then
						content=content.content
					else
						content=""
					end
				end
			end
			local gift=tonumber(v.gift)
			local reward={}
			local flick={}
			local worldWarPoint=0
			if v.sendermsg then
			   userParm = v.sendermsg
			end
			if gift==3 then
				if v.item and tonumber(v.item) then
					worldWarPoint=tonumber(v.item)
				end
				title=getlocal("world_war_rank_reward_point_title")
			else
				if gift==6 then
					content=getlocal("email_content_str1")
				end
				if v.item and type(v.item)=="table" and v.item.q then
					reward=v.item.q
					flick=v.item.f or {}
				end
			end
			local isReward=tonumber(v.isreward)
			if buyGold and buyGold > 0 and sender == 0 and mailType == 1 then
				title=getlocal("recharge_email_title")
				content=getlocal("recharge_email_content",{buyGold})
			end
			if buyGold2 and buyGold2 > 0 and sender == 0 and mailType == 1 then
				require "luascript/script/config/gameconfig/dylbCfg"
    			
				title=getlocal("ac_subscribe_email_title")
				content=getlocal("ac_subscribe_email_desc",{dylbCfg.giftList[1].showValue, dylbCfg.giftList[1].days})
			end
			if buyGold3 and buyGold3 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_zglb_email_title")
				local costNum=G_getMoney_ac(buyGold3)
				content=getlocal("ac_zglb_email_desc",{costNum,buyGold})
			end
			if buyGold4 and buyGold4 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_ryml_email_title")
				local costNum=G_getMoney_ac(buyGold4)
				content=getlocal("ac_ryml_email_desc",{costNum,buyGold})
			end
			if buyGold5 and buyGold5 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_qghd_email_title")
				content=getlocal("ac_qghd_email_desc")
			end

			if buyGold7 and buyGold7 > 0 and sender == 0 and mailType == 1 then
			    if addGold and addGold > 0 then
					title=getlocal("flk_email_title")
					content=getlocal("flk_email_desc",{addGold})
					if G_isGermony() then
						emailData[etype][k].content=getlocal("recharge_email_content",{buyGold})
					end
				else
					title=getlocal("recharge_email_title")
					content=getlocal("recharge_email_content",{buyGold})
				end
			end
			if buyGold8 and buyGold8 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_qhpd_email_title")
				local costNum=G_getMoney_ac(buyGold8)
				content=getlocal("ac_qhpd_email_desc", costNum, buyGold)
			end
			if buyGold9 and buyGold9 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_dybjj_email_title")
				local costNum=G_getMoney_ac(buyGold9)
				content=getlocal("ac_dybjj_email_desc", costNum, buyGold)
			end
			if buyGold10 and buyGold10 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_jzzz_email_title")
				local costNum=G_getMoney_ac(buyGold10)
				content=getlocal("ac_jzzz_email_desc", costNum, buyGold)
			end
			if buyGold11 and buyGold11 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_jtkcd_email_title")
				local costNum=G_getMoney_ac(buyGold11)
				content=getlocal("ac_jtkcd_email_desc", costNum, buyGold)
			end
			if buyGold12 and buyGold12 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_zzjx_email_title")
				local costNum=G_getMoney_ac(buyGold12)
				content=getlocal("ac_zzjx_email_desc", costNum, buyGold)
			end
			if buyGold13 and buyGold13 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_gpsj_email_title")
				local costNum=G_getMoney_ac(buyGold13)
				content=getlocal("ac_gpsj_email_desc_"..groupIndex, costNum, buyGold)
			end
			if buyGold14 and buyGold14 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_mjcs_email_title")
				local costNum=G_getMoney_ac(buyGold14)
				content=getlocal("ac_mjcs_email_desc", costNum, buyGold)
			end
			if buyGold15 and buyGold15 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_zzjx2_email_title_v16")
				local isCn = G_isZhCN()
				local costNum=G_getMoney_ac(buyGold15)
				local itemCfg = {{p={{p6385=1,index=1},{p6386=10,index=2}}}, {p={{p6385=3,index=1},{p6386=30,index=2}}},{p={{p6385=5,index=1},{p6386=50,index=2}}}, {p={{p6385=10,index=1},{p6386=100,index=2}}}, {p={{p6385=25,index=1},{p6386=1000,index=2}}}}
				local costNumTb = {{30,12},{98,68},{198,128},{328},{648}}
				local buyGoldTb = {{268,105},{910,625},{1950,1200},{3420},{8400}}
				local itemNum1 = 0
				local itemNum2 = 0
				if itemCfg[buyGold15] then
					itemNum1 = FormatItem(itemCfg[buyGold15])[1].num
					if FormatItem(itemCfg[buyGold15])[2] then
						itemNum2 = FormatItem(itemCfg[buyGold15])[2].num
					end
				end
				if buyGold15Q and buyGold15Q == true then
					costNum = costNumTb[buyGold15][2]
					--buyGold = buyGoldTb[buyGold15][2]
				else
					costNum = costNumTb[buyGold15][1]
					--buyGold = buyGoldTb[buyGold15][1]
				end
				if isCn == false then
					costNum=G_getMoney_ac(buyGold15+1)
				end
				if zzjx2CfgVersion then -- zzjx2的配置版本（直接读后端传过来的版本对应的配置）
					require "luascript/script/config/gameconfig/zzjx2Cfg"
					local acCfg = zzjx2Cfg["cfg"..zzjx2CfgVersion]
					local chargeList = acCfg.chargeList
					if chargeList[buyGold15] then
						local reward = chargeList[buyGold15][1].reward
						local rewardFormat = FormatItem(reward, nil, true)										
						if rewardFormat[2] then
							itemNum1 = rewardFormat[2].num
						end
						if rewardFormat[1] then
							itemNum2 = rewardFormat[1].num
						end
					end
				end

				content=getlocal("ac_zzjx2_email_desc_v11", {costNum, buyGold, itemNum2, itemNum1})
			end
			if buyGold16 and buyGold16 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_mrthlb_email_title")
				local costNum=G_getMoney_ac(buyGold16)
				if G_isGermony() == true then
					costNum=G_getMoney_new(buyGold16)
				end
				content=getlocal("ac_mrthlb_email_desc", costNum, buyGold)

				if isMrthlbBatchBought == 1 and vipPointGetNum > 0 then -- 打包购买的邮件
					require "luascript/script/config/gameconfig/mrthlbCfg"
					local showAcCfg = mrthlbCfg["cfg"..mrthlbCfgVersion]
					local price = showAcCfg.totalPCN -- 档位
					local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
					local moneyNumP = RMBTb[price].rmb
					if G_isGermony() == true then
						price = showAcCfg.totalPGER
						moneyNumP=G_getMoney_new(price)
					end
					emailData[etype][k].content=getlocal("ac_mrthlb_email_desc1",{moneyNumP, vipPointGetNum})
				end
			end
			if buyGold17 and buyGold17 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_nqct_email_title")
				local costNum=G_getMoney_ac(buyGold17)
				content=getlocal("ac_nqct_email_desc", costNum, buyGold)
				if G_isGermony() == true then
					content=getlocal("ac_nqct_email_desc_GE", costNum, buyGold)
				end
			end
			if buyGold18 and buyGold18 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_ydlb_email_title")
				local costNum=G_getMoney_ac(buyGold18)
				content=getlocal("ac_ydlb_email_desc", costNum, buyGold)
			end
			if buyGold19 and buyGold19 > 0 and sender == 0 and mailType == 1 then -- 团结礼包
				title=getlocal("ac_tjlb_email_title")
				local costNum=G_getMoney_ac(buyGold19)
				content=getlocal("ac_tjlb_email_desc", costNum, buyGold)
			end
			if buyGold20 and buyGold20 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_hygd_email_title")
				require "luascript/script/config/gameconfig/hygdCfg"
				local price = 0
				local vipPoint = 0
				for k, v in pairs(hygdCfg.cfg1.giftList) do
					for m, n in pairs(v) do
						if G_isZhCN() == false then
							if (n.chargeGem == (hygdZgmatch - zgmatchCfg.hygd + 1)) then
								price = G_getMoney_ac((hygdZgmatch - zgmatchCfg.hygd + 1))
								vipPoint = n.vipPointGem
								if price == 0 then
									price = G_getMoney_new((hygdZgmatch - zgmatchCfg.hygd + 1))
								end
							end
						else
							if (n.chargeCN == (hygdZgmatch - zgmatchCfg.hygd + 1)) then
								local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
								price=RMBTb[(hygdZgmatch - zgmatchCfg.hygd + 1)].rmb
								vipPoint = n.vipPointCN
							end
						end
					end
				end
				-- hygdZgmatch
				-- buyGold20--i
				content=getlocal("ac_hygd_email_desc", price, vipPoint)
			end
			if buyGold21 and buyGold21 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_yfqh_email_title")
				local costNum=G_getMoney_ac(buyGold21)
				content=getlocal("ac_yfqh_email_desc", {costNum})
			end

			if buyGold22 and buyGold22 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_dlft_email_title")
				local costNum=G_getMoneyName(buyGold22)
				content=getlocal("ac_dlft_email_desc", {costNum})
			end

			if buyGold28 and buyGold28 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("lldj_email_gift_title")
				local costNum=G_getMoney_ac(buyGold28)
				content=getlocal("lldj_email_gift_desc", {costNum})
			end

			-- 2022年愚人节礼包
			if buyGold23 and buyGold23 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_yrj2022_email_title")
				local costNum=G_getMoney_ac(buyGold23)
				if G_isGermony() == true then
					costNum=G_getMoney_new(buyGold23)
				end
				content=getlocal("ac_yrj2022_email_desc", {costNum})
			end

			-- 2022年复活节探宝礼包
			if buyGold24 and buyGold24 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_fhjtb_email_title")
				local costNum=G_getMoney_ac(buyGold24)
				if G_isGermony() == true then
					costNum=G_getMoney_new(buyGold24)
				end
				content=getlocal("ac_fhjtb_email_desc", {costNum})
			end
			
			-- 金牛踏蹄直购邮件
			if buyGold25 and buyGold25 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_jntt_email_title")
				local costNum=G_getMoney_ac(buyGold25)
				local descKey = "ac_jntt_email_desc"
				if G_isGermony() == true then
					costNum=G_getMoney_new(buyGold25)
					descKey = "ac_jntt_email_desc_GE"
				end
				content=getlocal(descKey, {costNum})
			end

			--奋起直追
			if buyGold26 and buyGold26 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_fqzz_email_title")
				local costNum=G_getMoney_ac(buyGold26)
				if G_isGermony() == true then
					costNum=G_getMoney_new(buyGold26)
				end
				content=getlocal("ac_fqzz_email_desc", {costNum})
			end

			-- 登录基金直购邮件
			if buyGold27 and buyGold27 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_dljj_email_title")
				local costNum=G_getMoneyName(buyGold27)
				content=getlocal("ac_dljj_email_desc", {costNum,getlocal("ac_dljj_rewardList"..dljjIdx)})
			end

			-- 擦拭阵型直购邮件
			if buyGold29 and buyGold29 > 0 and sender == 0 and mailType == 1 then
				title=getlocal("ac_cszx_email_title")
				local costNum=G_getMoneyName(buyGold29)
				content=getlocal("ac_cszx_email"..cszxIdx.."_desc", {costNum,cszxIdx})
			end

			--全民抢购直购邮件
			if buyGold30 and buyGold30 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_qmqg_email_title")
				local costNum = G_getMoneyName(buyGold30)
				content = getlocal("ac_qmqg_email_desc",{costNum})
			end

			-- 福运满满充值邮件
			if buyGold32 and buyGold32 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_fymm_email_title")
				local costNum = G_getMoneyName(buyGold32)
				content = getlocal("ac_fymm_email_desc",{costNum})
			end

			-- 极致培养直购邮件
			if buyGold33 and buyGold33 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_jzpy_email_title")
				local costNum = G_getMoneyName(buyGold33)
				content = getlocal("ac_jzpy_email_desc",{costNum,vipPoint})
			end

			-- 补给科技进化活动充值邮件
			if buyGold34 and buyGold34 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_kjjh_email_title")
				local costNum = G_getMoneyName(buyGold34)
				content = getlocal("ac_kjjh_email_desc",{costNum})
			end

			-- 夺宝争霸活动充值邮件
			if buyGold35 and buyGold35 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_dbzb_email_title")
				local costNum = G_getMoneyName(buyGold35)
				content = getlocal("ac_dbzb_email_desc",{costNum})
			end
			-- 夺宝争霸活动充值邮件
			if buyGold36 and buyGold36 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_dbzb_email_title")
				local costNum = G_getMoneyName(buyGold36)
				content = getlocal("ac_sjbzl_email_desc",{costNum})
			end

			-- 远海侦查直购邮件
			if buyGold37 and buyGold37 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_yhzc_email_title")
				local costNum = G_getMoneyName(buyGold37)
				content = getlocal("ac_yhzc_email_desc",{costNum})
			end

			-- 新年礼盒直购邮件
			if buyGold38 and buyGold38 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_xnlh_email_title")
				local costNum = G_getMoneyName(buyGold38)
				content = getlocal("ac_xnlh_email_desc",{costNum})
			end

			-- 新版福利装扮直购邮件
			if buyGold39 and buyGold39 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_flzb_email_title")
				local costNum = G_getMoneyName(buyGold39)
				content = getlocal("ac_flzb_email_desc",{costNum})
			end

			-- 战争传记直购邮件
			if buyGold40 and buyGold40 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("warTale_zgEmail_title")
				local costNum = G_getMoneyName(buyGold40)
				content = getlocal("warTale_zgEmail_desc"..zzzjGiftIdx,{costNum})
			end

			-- 飞艇演习直购邮件
			if buyGold44 and buyGold44 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_ftyx_Email_title")
				local costNum = G_getMoneyName(buyGold44)
				content = getlocal("ac_ftyx_Email_desc",{costNum})
			end

			if buyGold45 and buyGold45 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_jjry_Email_title")
				local costNum = G_getMoneyName(buyGold45)
				content = getlocal("ac_jjry_Email_desc",{costNum})
			end

			if buyGold46 and buyGold46 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_kxz_Email_title")
				local costNum = G_getMoneyName(buyGold46)
				content = getlocal("ac_kxz_Email_desc",{costNum})
			end

			-- 深海采集直购邮件
			if buyGold41 and buyGold41 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_shcj_email_title")
				local costNum = G_getMoneyName(buyGold41)
				content = getlocal("ac_shcj_email_desc",{costNum})
			end

			-- 幸运采购直购邮件
			if buyGold42 and buyGold42 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_xycg_email_title")
				local costNum = G_getMoneyName(buyGold42)
				content = getlocal("ac_xycg_email_desc",{costNum})
			end

			-- 军团演习直购邮件
			if buyGold43 and buyGold43 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("seaDrillWar_email_title3")
				local costNum = G_getMoneyName(buyGold43)
				content = getlocal("seaDrillWar_email_desc3",{costNum})
			end

			-- 王者之争解锁战令直购邮件
			if buyGold47 and buyGold47 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("kingBattle_email_title_zhigou") 
				local costNum = G_getMoneyName(buyGold47)
				content = getlocal("kingBattle_email_content_zhigou",{costNum})
			end

			-- 欧洲杯购买特权直购邮件
			if buyGold48 and buyGold48 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("sjb_mail_vip_buy_title"..buyGold48)
				local costNum = G_getMoneyName(buyGold48)
				content = getlocal("sjb_main_vip_buy_desc"..buyGold48)
			end

			-- 军营箱子直购邮件
			if buyGold49 and buyGold49 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_jyxz_email_title")
				local costNum = G_getMoneyName(buyGold49)
				content = getlocal("ac_jyxz_email_desc",{costNum})
			end

			-- 下水试航直购邮件
			if buyGold50 and buyGold50 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_xssh_email_title")
				local costNum = G_getMoneyName(buyGold50)
				content = getlocal("ac_xssh_email_desc",{costNum})
			end

			-- 舰队编制挖矿直购邮件
			if buyGold51 and buyGold51 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ship_wk_email_title")
				local costNum = G_getMoneyName(buyGold51)
				content = getlocal("ship_wk_email_content",{costNum})
			end

			-- 深海挖掘直购邮件
			if buyGold52 and buyGold52 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ship_shwj_email_title")
				local costNum = G_getMoneyName(buyGold52)
				content = getlocal("ship_shwj_email_content",{costNum})
			end

			-- 充值4选1
			if buyGold53 and buyGold53 > 0 and sender == 0 and mailType == 1 then
				local titleVer = 1
				if acCzsxyVoApi then
					titleVer = acCzsxyVoApi:getTitleVer()
				end
				title=getlocal("ac_czsxy_email_titlev2",{getlocal("activity_czsxy_title_v"..titleVer)})
				local costNum = G_getMoneyName(buyGold53)
				content = getlocal("ac_czsxy_email_descv2",{costNum,getlocal("activity_czsxy_title_v"..titleVer)})
			end

			-- 礼花工坊
			if buyGold54 and buyGold54 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_lhgf_email_title")
				local costNum = G_getMoneyName(buyGold54)
				content = getlocal("ac_lhgf_email_desc",{costNum})
			end

			-- 贸易战升级列车（直购）
			if buyGold55 and buyGold55 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("tradeWar_email_title")
				local costNum = G_getMoneyName(buyGold55)
				content = getlocal("tradeWar_email_desc",{costNum})
			end

			if buyGold56 and buyGold56 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_lhlj_czlb_email_title")
				local costNum = G_getMoneyName(buyGold56)
				content = getlocal("ac_lhlj_czlb_email_desc",{costNum})
			end

			if buyGold57 and buyGold57 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_lhlj_056_email_title")
				local costNum = G_getMoneyName(buyGold57)
				content = getlocal("ac_lhlj_056_email_desc",{costNum})
			end

			-- double12
			if buyGold60 and buyGold60 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_double12_email_title")
				local costNum = G_getMoneyName(buyGold60)
				content = getlocal("ac_double12_email_desc",{costNum})
			end
			if buyGold9999 and buyGold9999 > 0 and sender == 0 and mailType == 1 then
				local strTb=Split(buyGold9999,"_")
				title = getlocal("ac_email_pay_title_"..strTb[1])
				local costNum = G_getMoneyName(tonumber(strTb[2]))
				content = getlocal("ac_email_pay_desc_"..strTb[1],{costNum})
			end

			--年中促销直购邮件
			if buyGold31 and buyGold31 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_nzcx_email_title")
				local costNum = G_getMoneyName(buyGold31)
				content = getlocal("ac_nzcx_email_desc",{costNum})
			end

			-- 异星转换器充值邮件
			if buyGold58 and buyGold58 > 0 and sender == 0 and mailType == 1 then
				title = getlocal("ac_yxzhq_email_title")
				local costNum = G_getMoneyName(buyGold58)
				content = getlocal("ac_yxzhq_email_desc",{costNum})
			end
			

		    vo:initWithData(eid,sender,from,to,title,content,time,isRead,nil,gift,reward,isReward,flick,nil,lockState,worldWarPoint,headlinesData)
			if resultValue then
				vo:setResultValue(resultValue)
			end
			if emailData[mailType].mails==nil then
				emailData[mailType].mails={}
			end
		    table.insert(emailData[mailType].mails,vo)
			local function sortAsc(a, b)
				if a.time and b.time then
					return a.time > b.time
				end
			end
			table.sort(emailData[mailType].mails,sortAsc)
			if emailData[mailType].mailNum==nil then
				emailData[mailType].mailNum=0
			end
			emailData[mailType].mailNum=emailData[mailType].mailNum+1
		end
	end
	local numMax = self.maxNum.receive
	if mailType == 2 then
		numMax = self.maxNum.report
	elseif mailType == 3 then
		numMax = self.maxNum.send
	end

	if (emailData[mailType].mails and SizeOfTable(emailData[mailType].mails)>numMax) or (emailData[mailType].mailNum and emailData[mailType].mailNum>numMax) then
		emailData[mailType].mailNum=numMax
		emailData[mailType].isHas=false
	end
	local waitRemoveIndex = numMax+1
	while (emailData[mailType].mails and SizeOfTable(emailData[mailType].mails)>numMax) do
		local mail = emailData[mailType].mails[waitRemoveIndex]
		if mail and (mail.lockState == nil or mail.lockState == 0 or base.lockEmail == 0) then
			table.remove(emailData[mailType].mails,waitRemoveIndex)
		end
		waitRemoveIndex = waitRemoveIndex - 1
	end

    if mailType==3 and (self:getFlag(mailType)==-1 or self:getFlag(mailType)==nil) then
    else
        --self:setRefreshFlag(mailType,0)
        self:setFlag(mailType,0)
    end
end

function emailVoApi:formatReport(data,eid,time)
	--data={info={attacker,attackerName,attackerLevel,defenser,defenserName,defenserLevel,islandType,islandOwner,islandLevel,place={1,1},ts,credit,isVictory},...} 战斗数据
	local reportData
	--类型 1.战斗 2.侦查 3.返航 4.采集部队返回报告 5.查找目标基地 6.查找目标部队 7.攻击世界叛军 9.击飞奖励邮件 10.被击飞的报告
	local reportType=tonumber(data.type)
	local battleData=data.info
	local rebelData=data.rebel --叛军数据
	--战斗信息
	local time=time
	local attacker={id=0,name="",level=0,allianceName="",vip=0,fc=0,pic=nil}--,vip=玩家VIP,fc=玩家战斗力,pic=玩家头像信息
	local defender={id=0,name="",level=0,allianceName="",vip=0,fc=0,pic=nil}
	local islandOwner=0
	local islandType=0
	local place={x=0,y=0}
	local attackerPlace={x=0,y=0}
	local level=0
	local isVictory=0
	local returnType=1
	local name=""
	local credit=0
	local helpStr=""
	local attackerAllianceName=""
	local defenderAllianceName=""
	local accessory=data.aey or {}
	local aLandform=0 --攻击方地形类型
	local dLandform=0 --防守方地形类型
	local landform=0  --侦查地形类型
	local rp=data.rp or {0,0} --军功
	local hero=data.hh or {{{},0},{{},0}} --英雄信息
	local richLevel=0
	local battleRichLevel=0
	local cityBoom = 0 -- 目标繁荣度
	local fromWay = 0 -- 目标坐标获取方式 0-未使用道具  1-使用道具

	local fleetload=0

	local targetName=""
	local allianceName=""
	local power=0
	local glory={0,0}
	local searchtype=1
	local leftTime=0
	local curRes=0
	local isHasFleet=false
	local sequip = nil
	--叛军部分数据
	local pic=1 --头像
	local pic2 = nil--头像框和挂饰等
	local multiNum=0 --攻击倍数
	local rebelLv=1 --叛军等级
	local rebelID=1 --叛军编号
	local rebelTotalLife=0 --叛军总血量
	local rebelLeftLife=0 --叛军剩余血量
	local reduceLife=0 --本次攻击打掉叛军血量
	local attNum=0 	--连续几次攻击
	local expireTs=0 --过期时间(逃跑)

	local goldMineLv=0
	local disappearTime=0

	local helpDefender=data.helpDefender
	if helpDefender then
		if type(helpDefender)=="table" then
			helpStr=""
		elseif tostring(helpDefender) then
			helpStr=tostring(helpDefender)
		end
	end

	if battleData~=nil then
        attackerAllianceName=tostring(battleData.AAName) or ""
        defenderAllianceName=tostring(battleData.DAName) or ""

		if battleData.aLandform then
			aLandform=tonumber(battleData.aLandform) or 0
		end

		if battleData.dLandform then
			dLandform=tonumber(battleData.dLandform) or 0
		end

		if battleData.landform then
			landform=tonumber(battleData.landform) or 0
		end

		if battleData.ts~=nil then
			time=battleData.ts
		end
	
		if battleData.attacker then
			attacker={id=battleData.attacker,name=tostring(battleData.attackerName),level=battleData.attackerLevel,allianceName=attackerAllianceName,vip=battleData.attackerVip,fc=battleData.attackerFc,pic=battleData.attackerPic}
		end
		if battleData.defenser then
			defender={id=battleData.defenser,name=tostring(battleData.defenserName),level=battleData.defenserLevel,allianceName=defenderAllianceName,vip=battleData.defenserVip,fc=battleData.defenserFc,pic=battleData.defenserPic}
		end
	
		if battleData.islandOwner then
			islandOwner=tonumber(battleData.islandOwner)
		end

		if battleData.islandType then
			islandType=tonumber(battleData.islandType)
		end
		if battleData.place then
			place={x=tonumber(battleData.place[1] or 0),y=tonumber(battleData.place[2] or 0)}
		end
		if battleData.attackerPlace then
			attackerPlace={x=tonumber(battleData.attackerPlace[1] or 0),y=tonumber(battleData.attackerPlace[2] or 0)}
		elseif battleData.AttackerPlace then
			attackerPlace={x=tonumber(battleData.AttackerPlace[1] or 0),y=tonumber(battleData.AttackerPlace[2] or 0)}
		end
		if battleData.islandLevel then 
			level=tonumber(battleData.islandLevel)
			rebelLv=tonumber(battleData.islandLevel)
		elseif battleData.level then
			level=tonumber(battleData.level)
		end

		if battleData.rettype then
			returnType=tonumber(battleData.rettype)
		end
		if islandType == 8 then
			returnType = 8
		end
	
		if battleData.name then
			name=tostring(battleData.name)
		end
		
		if battleData.isVictory~=nil then
			isVictory=battleData.isVictory
		end
	
		credit=tonumber(battleData.reputation)
		if credit==nil then
			credit=0
		end

		-- local helpDefender=battleData.helpDefender
		-- if helpDefender then
		-- 	if type(helpDefender)=="table" then
		-- 		for k,v in pairs(helpDefender) do
		-- 			helpStr=helpStr..v.."\t\t\t"
		-- 		end
		-- 	else
		-- 		helpStr=helpDefender
		-- 	end
		-- end

		if battleData.mapHeat then
			if battleData.mapHeat.point and battleData.mapHeat.ts then
				local richminePoint=tonumber(battleData.mapHeat.point) or 0
				local richmineTs=tonumber(battleData.mapHeat.ts) or 0
				local hasDefender=false
				if battleData.defenser and islandType~=6 then
					hasDefender=true
				end
				richLevel=worldBaseVoApi:getRichMineLv(hasDefender,richmineTs,richminePoint,time)
			end
		end

		-- 接收繁荣度
		if battleData.boom then
			cityBoom = battleData.boom
		end

		--搜索雷达和间谍卫星部分
		if battleData.target then
			targetName=battleData.target
		end
		if battleData.aName then
			allianceName=battleData.aName
		end
		if battleData.power then
			power=battleData.power
		end
		if battleData.glory then
			glory=battleData.glory
		end
		if battleData.searchtype then
			searchtype=battleData.searchtype
		end
		if battleData.leftTime then
			leftTime=battleData.leftTime
		end
		if battleData.curRes then
			curRes=battleData.curRes
		end
		if battleData.isHasFleet then
			isHasFleet=battleData.isHasFleet
		end
	end

	if rebelData then
		if rebelData.reduceLife then
			reduceLife=tonumber(rebelData.reduceLife) or 0
		end
		if rebelData.rebelTotalLife then
			rebelTotalLife=tonumber(rebelData.rebelTotalLife) or 0
		end
		if rebelData.rebelLeftLife then
			rebelLeftLife=tonumber(rebelData.rebelLeftLife) or 0
			if rebelLeftLife<0 then
				--得出本次攻击前叛军血量，去除冗余血量
				reduceLife=reduceLife+rebelLeftLife 
				rebelLeftLife=0
			end
		end
		if reduceLife>rebelTotalLife then
			reduceLife=rebelTotalLife
		end

		if rebelData.multiNum then
			multiNum=tonumber(rebelData.multiNum) or 0
		end
		if rebelData.pic then
			pic=rebelData.pic or 1
		end

		if rebelData.bpic or rebelData.apic then
			pic2={rebelData.bpic,rebelData.apic}
		end

		if rebelData.rebelID then
			rebelID=tonumber(rebelData.rebelID) or 1
		end
		if rebelData.rebelLv then
			rebelLv=tonumber(rebelData.rebelLv) or 1
		end
		if rebelData.attNum then
			attNum=tonumber(rebelData.attNum) or 0
		end
		if rebelData.rebelExpireTs then
			expireTs=tonumber(rebelData.rebelExpireTs) or 0
		end

		if reportType==3 and returnType==2 then
			returnType=9
			islandType=7
		end
	end

	if battleData.fleetload then
		fleetload=tonumber(battleData.fleetload)
	elseif battleData.maxRes then
		fleetload=tonumber(battleData.maxRes)
	end
    if data.rLv then
		battleRichLevel=tonumber(data.rLv)
	end

	if data.goldMineLv then
		goldMineLv=tonumber(data.goldMineLv)
	end

	if data.goldLeftTime then
		disappearTime=tonumber(data.goldLeftTime)
	end
	
	--战斗奖励
	local awardTab={}
	local commonResourceR = {}
	if data.resource and reportType==1 and data.rewards then
		local rFormat = FormatItem(data.rewards)
		for k, v in pairs(rFormat) do
			if v.type == "u" and (v.key == "gold" or v.key == "r1" or v.key == "r2" or v.key == "r3" or v.key == "r4") then
				commonResourceR[v.key] = v.num
			else
				table.insert(awardTab, v)
			end
		end
	else
		if data.rewards then
			awardTab=FormatItem(data.rewards)
		end
	end
	--战斗损失
	local lostShip={
		attackerLost={},
		defenderLost={},
		attackerTotal={},
		defenderTotal={}
	}
	if data.destroy then
		local attackerLost=data.destroy.attacker
		local defenderLost=data.destroy.defenser
		if attackerLost then
			lostShip.attackerLost=FormatItem({o=attackerLost},false)
		end
		if defenderLost then
			lostShip.defenderLost=FormatItem({o=defenderLost},false)
		end
	end
	if data.tank then
        local attackerTotal = data.tank.a
        local defenderTotal = data.tank.d
        if attackerTotal then
        	lostShip.attackerTotal =FormatItem({o=attackerTotal},false)
        end
        if defenderTotal then
        	lostShip.defenderTotal =FormatItem({o=defenderTotal},false)
        end

    end
	--防守兵力
	local shipTab={}
	local defendShip=data.defendShip
	if defendShip~=nil and type(defendShip)=="table" then
		for k,v in pairs(defendShip) do
			if v and v[1] and v[2] and v[2]>0 then
				local key=v[1]
				local num=v[2]
				local name,pic,desc=getItem(key,"o")
				table.insert(shipTab,k,{name=name,pic=pic,num=num,key=key})
			else
				table.insert(shipTab,k,{})
			end
		end
	end
	--资源
	local resource=data.resource
	local resourceName={u={r1=0,r2=0,r3=0,r4=0,gold=0},r={},ad={},uniformTech={}}
	local resourceTab=FormatItem(resourceName)
	if resource then
		if reportType==1  then
			--战斗掠夺或被掠夺资源
			local realResTab={u={},r={}}
			local battleRes=resource.battle
			-- local baseRes=0
			if battleRes~=nil then
				for k,v in pairs(resourceName.u) do
					if battleRes[k]~=nil then
						--print("battleRes: ",k,v,battleRes[k])
						-- resourceName.u[k]=battleRes[k]
						realResTab.u[k]=battleRes[k]
						-- baseRes=battleRes[k]
					end
				end
				-- resourceTab=FormatItem(resourceName)
			end
			--金矿系统会掠夺金币
			if resource.robGems and resource.leftGems and goldMineLv and goldMineLv>0 then
				local isAttacker=false
				local playerName=playerVoApi:getPlayerName()
				if tostring(playerName)==tostring(battleData.attackerName) then
					isAttacker=true
				end
				local gemsCount=0
				if isAttacker==true then
					gemsCount=resource.robGems
				else
					gemsCount=resource.leftGems
				end
				if gemsCount>0 then
					realResTab.u.gems=tonumber(gemsCount)
				end
			end
			if resource.alienRes then
				for k,v in pairs(resource.alienRes) do
					if v>0 then
						realResTab.r[k]=v
					end
				end
			end
			if resource.uniformTech then --  军装制作技术道具
				for k,v in pairs(resource.uniformTech) do
					if v>0 then
						realResTab.uniformTech[k]=v
					end
				end
			end
			if commonResourceR and next(commonResourceR) then
				for k, v in pairs(commonResourceR) do
					if realResTab.u[k] == nil then
						realResTab.u[k] = 0
					end
					realResTab.u[k] = realResTab.u[k] + v
				end
			end

			resourceTab=FormatItem(realResTab)
		elseif reportType==2 then
			--收集资源
			if islandType<6 and islandOwner>0 then
				local collect={}
				local collectRes=resource.collect
				if collectRes~=nil then
					for k,v in pairs(collectRes) do
						local name,pic=getItem(k,"u")
						pic=G_getResourceIcon(k)	
						if name and pic then
							table.insert(collect,{type="u",name=name,num=v,pic=pic})
						end
					end
					if resource.gems and resource.gems>0 then
						local name,pic=getItem("gems","u")
						pic=G_getResourceIcon("gems")
						table.insert(collect,{type="u",name=name,num=resource.gems,pic=pic})
					end
					if resource.alienRes then
						for k,v in pairs(resource.alienRes) do
							local name,pic=getItem(k,"r")
			              	local id=RemoveFirstChar(k)
		                    pic="alien_mines"..id.."_"..id..".png"
	                    	if name and pic then
								table.insert(collect,{type="r",name=name,num=v,pic=pic})
							end
						end
					end
					if resource.uniformTech then --  军装制作技术道具
						for k,v in pairs(resource.uniformTech) do
							local name,pic=getItem(k,"uniformTech")
	                    	if name and pic then
								table.insert(collect,{type="uniformTech",name=name,num=v,pic=pic})
							end
						end
					end
				end
				resourceTab=collect
			elseif islandType==6 then
				local collectRes=resource.battle
				if collectRes~=nil then
					for k,v in pairs(resourceName.u) do
						if collectRes[k]~=nil then
							resourceName.u[k]=collectRes[k]
						end
					end
					resourceTab=FormatItem(resourceName)
				end
			end
		elseif reportType==4 or reportType==6 then
			local collect={}
			local collectRes=resource.collect
			if collectRes~=nil then
				for k,v in pairs(collectRes) do
					local name,pic=getItem(k,"u")
					table.insert(collect,{type="u",key=k,name=name,num=tonumber(v),pic=pic})
				end
			end
			if resource.gems and resource.gems>0 then
				local name,pic=getItem("gems","u")
				table.insert(collect,{type="u",key=k,name=name,num=resource.gems,pic=pic})
			end
			if resource.alienRes then
				for k,v in pairs(resource.alienRes) do
					local name,pic=getItem(k,"r")
                	if name and pic then
						table.insert(collect,{type="r",key=k,name=name,num=v,pic=pic})
					end
				end
			end
			if resource.uniformTech then --  军装制作技术道具
				for k,v in pairs(resource.uniformTech) do
					local name,pic=getItem(k,"uniformTech")
                	if name and pic then
						table.insert(collect,{type="uniformTech",key=k,name=name,num=v,pic=pic})
					end
				end
			end
			if resource.ad then
				for k,v in pairs(resource.ad) do
					local name,pic=getItem(k,"ad")
					if name and pic then
						table.insert(collect,{type="ad",key=k,name=name,num=v,pic=pic})
					end
				end
			end
			if resource.cpem then
				for k,v in pairs(resource.cpem) do
					local name,pic=getItem(k,"cpem")
                	if name and pic then
						table.insert(collect,{type="cpem",name=name,num=v,pic=pic})
					end
				end
			end
			if resource.lphm then
				for k,v in pairs(resource.lphm) do
					local name,pic=getItem(k,"lphm")
                	if name and pic then
						table.insert(collect,{type="lphm",name=name,num=v,pic=pic})
					end
				end
			end
			if resource.nhsc then
				for k,v in pairs(resource.nhsc) do
					local name,pic=getItem(k,"nhsc")
                	if name and pic then
						table.insert(collect,{type="nhsc",name=name,num=v,pic=pic})
					end
				end
			end
			if resource.xrqd then
				for k,v in pairs(resource.xrqd) do
					local name,pic=getItem(k,"xrqd")
                	if name and pic then
						table.insert(collect,{type="xrqd",name=name,num=v,pic=pic})
					end
				end
			end

			if resource.xsnd then
				for k,v in pairs(resource.xsnd) do
					local name,pic=getItem(k,"xsnd")
                	if name and pic then
						table.insert(collect,{type="xsnd",name=name,num=v,pic=pic})
					end
				end
			end
			if resource.pjlx then
				for k,v in pairs(resource.pjlx) do
					local name,pic=getItem(k,"pjlx")
                	if name and pic then
						table.insert(collect,{type="pjlx",name=name,num=v,pic=pic})
					end
				end
			end

			if resource.zlcb then
				for k,v in pairs(resource.zlcb) do
					local name,pic=getItem(k,"p")
                	if name and pic then
						table.insert(collect,{type="zlcb",name=name,num=v,pic=pic})
					end
				end
			end

			if resource.allianceDinner then
				for k,v in pairs(resource.allianceDinner) do
					local name,pic=getItem(k,"allianceDinner")
                	if name and pic then
						table.insert(collect,{type="allianceDinner",name=name,num=v,pic=pic})
					end
				end
			end
			-- local retb={u={r1=10000000,r2=100000000,},r={r1=200000000,r2=100000000,r3=50000000}}
			-- collect=FormatItem(retb)
			resourceTab=collect
			if resource.qcbs then
				for k,v in pairs(resource.qcbs) do
					local name,pic=getItem(k,"qcbs")
                	if name and pic then
						table.insert(collect,{type="qcbs",name=name,num=v,pic=pic})
					end
				end
			end
			-- local retb={u={r1=10000000,r2=100000000,},r={r1=200000000,r2=100000000,r3=50000000}}
			-- collect=FormatItem(retb)
			resourceTab=collect

			if reportType==6 and searchtype==1 then
				for k,v in pairs(collect) do
					if v and v.num then
						curRes=v.num
					end
				end
				local maxRes=resource.maxRes
				if maxRes then
					for k,v in pairs(maxRes) do
						if v then
							fleetload=v
						end
					end
				end
			end
		end
	end

	print("111 fromWay",data.fromWay)
	-- 目标坐标的获取方式
	if data.fromWay then
		fromWay = tonumber(data.fromWay)
	end
	if data.equip then
		sequip = data.equip
	end

    local rebel={multiNum=multiNum,rebelLv=rebelLv,rebelID=rebelID,rebelTotalLife=rebelTotalLife,rebelLeftLife=rebelLeftLife,reduceLife=reduceLife,attNum=attNum,expireTs=expireTs,pic2 = pic2}

    local heroTrialData = data.anneal
    local armorData = data.armor
    local alienWeapon = data.alienWeapon
    local dmginfo = data.dmginfo
    local plane=data.plane
    local bdrate = data.bdrate
    local badge = data.badge
    local invader = data.invader
    local aitroops=data.aitroops
	local omegaBoss = data.omegaBoss
    local airShipId=data.airship
	local gatherDamageId = data.gatherDid
	local zjgxS20LoseRate=data.zjgx_s4_effect

	if data.ylbdMonster then
		if data.report and data.report.d.boatskin then
			local acVo = activityVoApi:getActivityVo("ylbd")
			if acVo and activityVoApi:isStart(acVo) == true and acVo.acCfg then
				local shipCfg = acVo.acCfg["monsterTroops"]
				local showSkinCfg = acVo.acCfg["showBoatSkin"]
				for k, v in pairs(shipCfg) do
					data.report.d.boatskin[2][v] = showSkinCfg[k]
				end
			end
		end
	end

	if reportType==1 then
		reportData={rid=eid,type=reportType,islandType=islandType,attacker=attacker,defender=defender,place=place,level=level,time=time,islandOwner=islandOwner,isVictory=isVictory,award=awardTab,resource=resourceTab,lostShip=lostShip,credit=credit,helpDefender=helpStr,helpDefenderInfo = data.helpDefenderInfo,report=data.report,attackerPlace=attackerPlace,accessory=accessory,aLandform=aLandform,dLandform=dLandform,acaward=data.acaward,rp=rp,hero=hero,cityBoom=cityBoom,fromWay=fromWay,superEquip=sequip,battleRichLevel=battleRichLevel,goldMineLv=data.goldMineLv,disappearTime=disappearTime,pic=pic,rebel=rebel,heroTrialData = heroTrialData,armor =armorData,alienWeapon=alienWeapon,dmginfo=dmginfo,domainType=battleData.domainType,domainBuildDura=battleData.domainBuildDura,plane=plane,bdrate=bdrate,badge=badge,invader=invader,aitroops=aitroops,omegaBoss=omegaBoss,airShipId=airShipId,gatherDamageId=gatherDamageId,zjgxS20LoseRate=zjgxS20LoseRate}
		reportData.ylbdMonster=data.ylbdMonster
		reportData.warLandBoom=data.warLv
	elseif reportType==2 then
		reportData={rid=eid,type=reportType,islandType=islandType,defender=defender,place=place,level=level,time=time,islandOwner=islandOwner,resource=resourceTab,defendShip=shipTab,helpDefender=helpStr,allianceName=defenderAllianceName,landform=landform,richLevel=richLevel,cityBoom=cityBoom,superEquip=sequip,goldMineLv=data.goldMineLv,disappearTime=disappearTime,rebel=rebel,plane=plane,badge=badge,aitroops=aitroops,airShipId=airShipId}
	elseif reportType==3 then
		reportData={rid=eid,type=reportType,returnType=returnType,islandType=islandType,name=name,place=place,level=level,allianceName=defenderAllianceName,superEquip=sequip,richLevel=battleRichLevel,goldMineLv=goldMineLv,rebel=rebel,plane=plane,badge=badge,aitroops=aitroops,airShipId=airShipId}
	elseif reportType==4 then
		reportData={rid=eid,type=reportType,returnType=returnType,islandType=islandType,name=name,place=place,level=level,allianceName=defenderAllianceName,superEquip=sequip,richLevel=battleRichLevel,goldMineLv=goldMineLv,time=time,fleetload=fleetload,resource=resourceTab,cityBoom=cityBoom,rebel=rebel,plane=plane,badge=badge,aitroops=aitroops,airShipId=airShipId}
	elseif reportType==5 or reportType==6 then
		reportData={rid=eid,type=reportType,returnType=returnType,islandType=islandType,name=targetName,place=place,level=level,allianceName=allianceName,richLevel=battleRichLevel,time=time,fleetload=fleetload,resource=resourceTab,power=power,glory=glory,searchtype=searchtype,leftTime=leftTime,curRes=curRes,isHasFleet=isHasFleet,defendShip=shipTab,superEquip=sequip,goldMineLv=goldMineLv,rebel=rebel,plane=plane,badge=badge,aitroops=aitroops,airShipId=airShipId}
	elseif reportType==9 or reportType==10 then
		reportData={rid=eid,type=reportType,returnType=returnType,allianceName=defenderAllianceName,time=time,award=awardTab,islandType=islandType,name=name,place=place,level=level,time=time}
	end
	return reportType, reportData
end

function emailVoApi:addReport(data,eid,time)
	local reportType,reportData = self:formatReport(data,eid,time)
	reportVoApi:addReport(reportType,reportData)
end

function emailVoApi:addContent(data)
	local eid=tonumber(data.eid)
	local etype=tonumber(data.type)
	local email=self:getEmailByEid(etype,eid)
	local sender = data.sender
	if email~=nil then
		local content=email.content
		local contentData=data.content
		if etype==2 then
			local report=reportVoApi:getReport(eid)
			if report==nil then
				local time=tonumber(data.ts)
				self:addReport(contentData,eid,time)
			end
		else
			if content==nil or content=="" then
				local emailData={self.receive.mails,self.report.mails,self.send.mails}
				local emails=emailData[etype]
				for k,v in pairs(emails) do
			        if tostring(eid)==tostring(v.eid) then
			        	if (etype==1 or etype==3) and type(contentData)=="table" and contentData.headlinesData then
			        		if contentData.headlinesData then
			        			emailData[etype][k].headlinesData=contentData.headlinesData
			        		end
			        		if contentData.content then
			        			emailData[etype][k].content=contentData.content
			        		end
			        	elseif etype==1 and data.gift and tonumber(data.gift)>=134 and tonumber(data.gift)<=141 then
			        		emailData[etype][k].content = getlocal("kingBattle_email_content"..(tonumber(data.gift)-133),{getlocal("oceanExpedition_battle_result_"..(2-(contentData.kingBattle_win or 0))),kingBattleVoApi:getAllianceNameStr({contentData.platid,contentData.zid,nil,contentData.name},true),G_getDateStr(data.ts,true,true),contentData.season,contentData.ranking})
			        	elseif etype==1 and type(contentData)=="table" and contentData.sswt_win then -- 海域争霸奖励邮件内容格式化
			        		if tonumber(data.gift) == 118 then
								emailData[etype][k].content = getlocal("serverSeaWarTeam_email_content1",{getlocal("oceanExpedition_battle_result_"..(contentData.sswt_win==1 and 1 or 2))})
							elseif tonumber(data.gift) == 119 then
								emailData[etype][k].content = getlocal("serverSeaWarTeam_email_content2",{getlocal("oceanExpedition_battle_result_"..(contentData.sswt_win==1 and 1 or 2))})
			        		end
			        	elseif etype==1 and type(contentData)=="table" and contentData.gold3 then
		        			local buyGold = tonumber(contentData.gold)
                            local buyGold3 = tonumber(contentData.gold3)
		        			if buyGold3 and buyGold3 > 0 then
		        				local costNum=G_getMoney_ac(buyGold3)
                                emailData[etype][k].content=getlocal("ac_zglb_email_desc",{costNum,buyGold})
		        			end
		        		elseif etype==1 and type(contentData)=="table" and contentData.gold4 then
		        			local buyGold = tonumber(contentData.gold)
                            local buyGold4 = tonumber(contentData.gold4)
		        			if buyGold4 and buyGold4 > 0 then
		        				local costNum=G_getMoney_ac(buyGold4)
                                emailData[etype][k].content=getlocal("ac_ryml_email_desc",{costNum,buyGold})
		        			end
		        		elseif etype==1 and type(contentData)=="table" and contentData.gold5 then
                            emailData[etype][k].content=getlocal("ac_qghd_email_desc")
						elseif etype==1 and type(contentData)=="table" and contentData.gold7 then
							local buyGold = tonumber(contentData.gold)
                            local addGold = tonumber(contentData.add)
                            if addGold > 0 then
								emailData[etype][k].content=getlocal("flk_email_desc",{addGold})
								if G_isGermony() then
									emailData[etype][k].content=getlocal("recharge_email_content",{buyGold})
								end
		        			else
		        				-- emailData[etype][k].title=getlocal("recharge_email_title")
		        				emailData[etype][k].content=getlocal("recharge_email_content",{buyGold})
		        			end
		        		elseif etype==1 and type(contentData)=="table" and contentData.gold8 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold8 = tonumber(contentData.gold8)
		        			if buyGold8 and buyGold8 > 0 then
		        				local costNum=G_getMoney_ac(buyGold8)
                                emailData[etype][k].content=getlocal("ac_qhpd_email_desc",{costNum,buyGold})
		        			end
		        		elseif etype==1 and type(contentData)=="table" and contentData.gold9 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold9 = tonumber(contentData.gold9)
		        			if buyGold9 and buyGold9 > 0 then
		        				local costNum=G_getMoney_ac(buyGold9)
                                emailData[etype][k].content=getlocal("ac_dybjj_email_desc",{costNum,buyGold})
		        			end
		        		elseif etype==1 and type(contentData)=="table" and contentData.gold10 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold10 = tonumber(contentData.gold10)
		        			if buyGold10 and buyGold10 > 0 then
		        				local costNum=G_getMoney_ac(buyGold10)
                                emailData[etype][k].content=getlocal("ac_jzzz_email_desc",{costNum,buyGold})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold11 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold11 = tonumber(contentData.gold11)
		        			if buyGold11 and buyGold11 > 0 then
		        				local costNum=G_getMoney_ac(buyGold11)
                                emailData[etype][k].content=getlocal("ac_jtkcd_email_desc",{costNum,buyGold})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold12 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold12 = tonumber(contentData.gold12)
							local vers = tonumber(contentData.v)
		        			if buyGold12 and buyGold12 > 0 then
		        				local costNum=G_getMoney_ac(buyGold12)
                                emailData[etype][k].content=getlocal("ac_zzjx_email_desc",{costNum,buyGold})
								if vers ~= nil and vers > 1 then --至臻精选邮件标题内容配置化 [2021/06/15 by wangdongqi]
									emailData[etype][k]:ischangeName(true)
									emailData[etype][k].title = getlocal("activity_zzjx_title_v"..(vers))
								end
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold13 then
                            local buyGold = tonumber(contentData.gold)
							local buyGold13 = tonumber(contentData.gold13)
							local groupIndex = 1
							if contentData.page then
								groupIndex = contentData.page
							end
		        			if buyGold13 and buyGold13 > 0 then
		        				local costNum=G_getMoney_ac(buyGold13)
                                emailData[etype][k].content=getlocal("ac_gpsj_email_desc_"..groupIndex,{costNum,buyGold})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold14 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold14 = tonumber(contentData.gold14)
		        			if buyGold14 and buyGold14 > 0 then
		        				local costNum=G_getMoney_ac(buyGold14)
                                emailData[etype][k].content=getlocal("ac_mjcs_email_desc",{costNum,buyGold})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold15 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold15 = tonumber(contentData.gold15)
							local zzjx2CfgVersion = contentData.cfg
		        			if buyGold15 and buyGold15 > 0 then
								local costNum=G_getMoney_ac(buyGold15)
								local isCn = G_isZhCN()
								local itemCfg = {{p={{p6385=1,index=1},{p6386=20,index=2}}}, {p={{p6385=2,index=1},{p6386=100,index=2}}},{p={{p6385=5,index=1},{p6386=200,index=2}}}, {p={{p6385=10,index=1},{p6386=400,index=2}}}, {p={{p6385=25,index=1},{p6386=1000,index=2}}}}
								local costNumTb = {{30,12},{98,68},{198,128},{328},{648}}
								local buyGoldTb = {{268,105},{910,625},{1950,1200},{3420},{8400}}
								local itemNum1 = 0
								local itemNum2 = 0
								local rewardName1
								local rewardName2
								if itemCfg[buyGold15] then
									itemNum1 = FormatItem(itemCfg[buyGold15])[1].num
									if FormatItem(itemCfg[buyGold15])[2] then
										itemNum2 = FormatItem(itemCfg[buyGold15])[2].num
									end
								end

								local chargeList
								if zzjx2CfgVersion then -- zzjx2的配置版本（直接读后端传过来的版本对应的配置）
									require "luascript/script/config/gameconfig/zzjx2Cfg"
									local acCfg = zzjx2Cfg["cfg"..zzjx2CfgVersion]
									chargeList = acCfg.chargeList
									if chargeList[buyGold15] then
										local reward = chargeList[buyGold15][1].reward
										local rewardFormat = FormatItem(reward, nil, true)										
										if rewardFormat[1] then
											itemNum1 = rewardFormat[1].num
											rewardName1 = rewardFormat[1].name
										end
										if rewardFormat[2] then
											itemNum2 = rewardFormat[2].num
											rewardName2 = rewardFormat[2].name
										end
									end
								end

								if contentData.q and contentData.q == true then
									costNum = costNumTb[buyGold15][2]
									--buyGold = buyGoldTb[buyGold15][2]
								else
									costNum = costNumTb[buyGold15][1]
									--buyGold = buyGoldTb[buyGold15][1]
								end
								if isCn == false then
									costNum=G_getMoney_ac(buyGold15)
									if chargeList and chargeList[buyGold15] then
										costNum = G_getMoney_ac(chargeList[buyGold15][1].price)
									end
								end
								local vers = tonumber(contentData.v)
                                emailData[etype][k].content=getlocal("ac_zzjx2_email_desc",{costNum,buyGold,itemNum2,itemNum1})
								if vers ~= nil and vers > 1 then --至臻精选邮件标题内容配置化 [2021/06/15 by wangdongqi]
									emailData[etype][k].content=getlocal("ac_zzjx2_email_desc_v"..(vers),{costNum,buyGold,itemNum2,itemNum1})
									if rewardName1 ~= nil and rewardName2 ~= nil then
										emailData[etype][k].content=getlocal("ac_zzjx2_email_desc_new",{costNum,buyGold,itemNum1,itemNum2,rewardName1 or "",rewardName2 or ""})
									elseif rewardName1 ~= nil or rewardName2 ~= nil then
										emailData[etype][k].content=getlocal("ac_zzjx2_email_desc_new1",{costNum,buyGold,itemNum1,rewardName1 or ""})
									end
								end
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold16 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold16 = tonumber(contentData.gold16)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold16].rmb
							if G_isGermony() == true then
								moneyNum=G_getMoney_new(buyGold16)
							end
		        			if buyGold16 and buyGold16 > 0 then
                                emailData[etype][k].content=getlocal("ac_mrthlb_email_desc",{moneyNum})
							end

							local isMrthlbBatchBought = contentData.lb999
							local vipPointGetNum = contentData.vp
							if isMrthlbBatchBought == 1 and vipPointGetNum > 0 then -- 打包购买的邮件
								require "luascript/script/config/gameconfig/mrthlbCfg"
								local cfgVersion = contentData.cfg
								local showAcCfg = mrthlbCfg["cfg"..cfgVersion]
								local price = showAcCfg.totalPCN -- 档位
								local moneyNumP = RMBTb[price].rmb
								if G_isGermony() == true then
									price = showAcCfg.totalPGER
									moneyNumP=G_getMoney_new(price)
								end

								emailData[etype][k].content=getlocal("ac_mrthlb_email_desc1",{moneyNumP, vipPointGetNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold17 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold17 = tonumber(contentData.gold17)
		        			if buyGold17 and buyGold17 > 0 then
								local str = getlocal("ac_nqct_email_desc",{})
								if G_isGermony() == true then
									str = getlocal("ac_nqct_email_desc_GE", {})
								end
                                emailData[etype][k].content=str
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold18 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold18 = tonumber(contentData.gold18)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold18].rmb
							if G_isZhCN() == false then
								moneyNum=G_getMoney_ac(buyGold18)
							end
		        			if buyGold18 and buyGold18 > 0 then
                                emailData[etype][k].content=getlocal("ac_ydlb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold19 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold19 = tonumber(contentData.gold19)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold19].rmb
    						if G_checkPlatIsUs()==true then
				                moneyNum=G_getMoney_us(buyGold19).money
				            elseif G_isZhCN() == false then
								moneyNum=G_getMoney_ac(buyGold19)
							end
		        			if buyGold19 and buyGold19 > 0 then
                                emailData[etype][k].content=getlocal("ac_tjlb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold20 then
							require "luascript/script/config/gameconfig/hygdCfg"
							local price = 0
							local vipPoint = 0
							hygdZgmatch = contentData.index
							buyGold20 = contentData.gold20
							for k, v in pairs(hygdCfg.cfg1.giftList) do
								for m, n in pairs(v) do
									if G_isZhCN() == false then
										if (n.chargeGem == (hygdZgmatch - zgmatchCfg.hygd + 1)) then
											price = G_getMoney_ac((hygdZgmatch - zgmatchCfg.hygd + 1))
											vipPoint = n.vipPointGem
											if price == 0 then
												price = G_getMoney_new((hygdZgmatch - zgmatchCfg.hygd + 1))
											end
										end
									else
										if (n.chargeCN == (hygdZgmatch - zgmatchCfg.hygd + 1)) then
											local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        									price=RMBTb[(hygdZgmatch - zgmatchCfg.hygd + 1)].rmb
											vipPoint = n.vipPointCN
										end
									end
								end
							end
							-- hygdZgmatch
							-- buyGold20--i
		        			if buyGold20 and buyGold20 > 0 then
                                emailData[etype][k].content=getlocal("ac_hygd_email_desc",{price,vipPoint})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold21 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold21 = tonumber(contentData.gold21)
		        			if buyGold21 and buyGold21 > 0 then
								if contentData.cfg and contentData.cfg == 5 then
									emailData[etype][k].content=getlocal("ac_yfqh_email_desc_v2",{G_getMoney_ac(buyGold21)})
								else
									emailData[etype][k].content=getlocal("ac_yfqh_email_desc",{G_getMoney_ac(buyGold21)})
								end
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold22 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold22 = tonumber(contentData.gold22)
		        			if buyGold22 and buyGold22 > 0 then
                                emailData[etype][k].content=getlocal("ac_dlft_email_desc",{G_getMoneyName(buyGold22)})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold23 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold23 = tonumber(contentData.gold23)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold23].rmb
							if G_isGermony() == true then
								moneyNum=G_getMoney_new(buyGold23)
							end
		        			if buyGold23 and buyGold23 > 0 then
                                emailData[etype][k].content=getlocal("ac_yrj2022_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold24 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold24 = tonumber(contentData.gold24)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold24].rmb
							if G_isGermony() == true then
								moneyNum=G_getMoney_new(buyGold24)
							end
		        			if buyGold24 and buyGold24 > 0 then
                                emailData[etype][k].content=getlocal("ac_fhjtb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold25 then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold25 = tonumber(contentData.gold25)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=G_getMoneyName(buyGold25)
		        			if buyGold25 and buyGold25 > 0 then
								local descKey = "ac_jntt_email_desc"
								if G_isGermony() == true then
									descKey = "ac_jntt_email_desc_GE"
								end

                                emailData[etype][k].content=getlocal(descKey,{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold26 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold26 = tonumber(contentData.gold26)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
							print(buyGold26)
    						local moneyNum=RMBTb[buyGold26].rmb
							if G_isGermony() == true then
								moneyNum=G_getMoney_new(buyGold26)
							end
		        			if buyGold26 and buyGold26 > 0 then
                                emailData[etype][k].content=getlocal("ac_fqzz_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold27 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold27 = tonumber(contentData.gold27)
    						local moneyNum=G_getMoneyName(buyGold27)
		        			if buyGold27 and buyGold27 > 0 then
                                emailData[etype][k].content=getlocal("ac_dljj_email_desc",{moneyNum,getlocal("ac_dljj_rewardList"..contentData.index)})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold28 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold28 = tonumber(contentData.gold28)
							local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    						local moneyNum=RMBTb[buyGold28].rmb
							if G_isGermony() == true then
								moneyNum=G_getMoney_new(buyGold28)
							end
							if G_checkPlatIsUs() == true then
								moneyNum=G_getMoneyName(buyGold28)
							end
		        			if buyGold28 and buyGold28 > 0 then
                                emailData[etype][k].content=getlocal("lldj_email_gift_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold29 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold29 = tonumber(contentData.gold29)
    						local moneyNum=G_getMoneyName(buyGold29)
		        			if buyGold29 and buyGold29 > 0 then
                                emailData[etype][k].content=getlocal("ac_cszx_email"..contentData.index.."_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold30 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold30 = tonumber(contentData.gold30)
    						local moneyNum=G_getMoneyName(buyGold30)
		        			if buyGold30 and buyGold30 > 0 then
                                emailData[etype][k].content=getlocal("ac_qmqg_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold32 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold32 = tonumber(contentData.gold32)
    						local moneyNum=G_getMoneyName(buyGold32)
		        			if buyGold32 and buyGold32 > 0 then
                                emailData[etype][k].content=getlocal("ac_fymm_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold33 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold33 = tonumber(contentData.gold33)
    						local moneyNum=G_getMoneyName(buyGold33)
		        			if buyGold33 and buyGold33 > 0 then
                                emailData[etype][k].content=getlocal("ac_jzpy_email_desc",{moneyNum,contentData.vippoint})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold31 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold31 = tonumber(contentData.gold31)
    						local moneyNum=G_getMoneyName(buyGold31)
		        			if buyGold31 and buyGold31 > 0 then
                                emailData[etype][k].content=getlocal("ac_nzcx_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold34 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold34 = tonumber(contentData.gold34)
    						local moneyNum=G_getMoneyName(buyGold34)
		        			if buyGold34 and buyGold34 > 0 then
                                emailData[etype][k].content=getlocal("ac_kjjh_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold35 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold35 = tonumber(contentData.gold35)
    						local moneyNum=G_getMoneyName(buyGold35)
		        			if buyGold35 and buyGold35 > 0 then
                                emailData[etype][k].content=getlocal("ac_dbzb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold36 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold36 = tonumber(contentData.gold36)
    						local moneyNum=G_getMoneyName(buyGold36)
		        			if buyGold36 and buyGold36 > 0 then
                                emailData[etype][k].content=getlocal("ac_sjbzl_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold37 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold37 = tonumber(contentData.gold37)
    						local moneyNum=G_getMoneyName(buyGold37)
		        			if buyGold37 and buyGold37 > 0 then
                                emailData[etype][k].content=getlocal("ac_yhzc_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold38 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold38 = tonumber(contentData.gold38)
    						local moneyNum=G_getMoneyName(buyGold38)
		        			if buyGold38 and buyGold38 > 0 then
                                emailData[etype][k].content=getlocal("ac_xnlh_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold39 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold39 = tonumber(contentData.gold39)
    						local moneyNum=G_getMoneyName(buyGold39)
		        			if buyGold39 and buyGold39 > 0 then
                                emailData[etype][k].content=getlocal("ac_flzb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold40 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold40 = tonumber(contentData.gold40)
    						local moneyNum=G_getMoneyName(buyGold40)
							local zzzjGiftIdx = contentData.index
		        			if buyGold40 and buyGold40 > 0 then
                                emailData[etype][k].content=getlocal("warTale_zgEmail_desc"..zzzjGiftIdx,{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold41 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold41 = tonumber(contentData.gold41)
    						local moneyNum=G_getMoneyName(buyGold41)
		        			if buyGold41 and buyGold41 > 0 then
                                emailData[etype][k].content=getlocal("ac_shcj_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold44 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold44 = tonumber(contentData.gold44)
    						local moneyNum=G_getMoneyName(buyGold44)
		        			if buyGold44 and buyGold44 > 0 then
                                emailData[etype][k].content=getlocal("ac_ftyx_Email_desc",{moneyNum})
							end

						elseif etype==1 and type(contentData)=="table" and contentData.gold45 then
							local buyGold = tonumber(contentData.gold)
							local buyGold45 = tonumber(contentData.gold45)
							local moneyNum=G_getMoneyName(buyGold45)
							if buyGold45 and buyGold45 > 0 then
								emailData[etype][k].content=getlocal("ac_jjry_Email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold46 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold46 = tonumber(contentData.gold46)
    						local moneyNum=G_getMoneyName(buyGold46)
		        			if buyGold46 and buyGold46 > 0 then
                                emailData[etype][k].content=getlocal("ac_kxz_Email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold42 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold42 = tonumber(contentData.gold42)
    						local moneyNum=G_getMoneyName(buyGold42)
		        			if buyGold42 and buyGold42 > 0 then
                                emailData[etype][k].content=getlocal("ac_xycg_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold43 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold43 = tonumber(contentData.gold43)
    						local moneyNum=G_getMoneyName(buyGold43)
		        			if buyGold43 and buyGold43 > 0 then
                                emailData[etype][k].content=getlocal("seaDrillWar_email_desc3",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold47 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold47 = tonumber(contentData.gold47)
    						local moneyNum=G_getMoneyName(buyGold47)
		        			if buyGold47 and buyGold47 > 0 then
                                emailData[etype][k].content=getlocal("kingBattle_email_content_zhigou",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold48 then
							local buyGold48 = tonumber(contentData.gold48)
							if buyGold48 and buyGold48 > 0 and contentData.index then
                                emailData[etype][k].content=getlocal("sjb_main_vip_buy_desc"..(tonumber(contentData.index) or 0))
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold49 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold49 = tonumber(contentData.gold49)
    						local moneyNum=G_getMoneyName(buyGold49)
		        			if buyGold49 and buyGold49 > 0 then
                                emailData[etype][k].content=getlocal("ac_jyxz_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold50 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold50 = tonumber(contentData.gold50)
    						local moneyNum=G_getMoneyName(buyGold50)
		        			if buyGold50 and buyGold50 > 0 then
                                emailData[etype][k].content=getlocal("ac_xssh_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold51 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold51 = tonumber(contentData.gold51)
    						local moneyNum=G_getMoneyName(buyGold51)
		        			if buyGold51 and buyGold51 > 0 then
                                emailData[etype][k].content=getlocal("ship_wk_email_content",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold52 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold52 = tonumber(contentData.gold52)
    						local moneyNum=G_getMoneyName(buyGold52)
		        			if buyGold52 and buyGold52 > 0 then
                                emailData[etype][k].content=getlocal("ship_shwj_email_content",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold53 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold53 = tonumber(contentData.gold53)
    						local moneyNum=G_getMoneyName(buyGold53)
		        			if buyGold53 and buyGold53 > 0 then
								local titleVer = 1
								if acCzsxyVoApi then
									titleVer = acCzsxyVoApi:getTitleVer()
								end
                                emailData[etype][k].content=getlocal("ac_czsxy_email_descv2",{moneyNum,getlocal("activity_czsxy_title_v"..titleVer)})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold54 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold54 = tonumber(contentData.gold54)
    						local moneyNum=G_getMoneyName(buyGold54)
		        			if buyGold54 and buyGold54 > 0 then
                                emailData[etype][k].content=getlocal("ac_lhgf_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold55 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold55 = tonumber(contentData.gold55)
    						local moneyNum=G_getMoneyName(buyGold55)
		        			if buyGold55 and buyGold55 > 0 then
                                emailData[etype][k].content=getlocal("tradeWar_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold56 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold56 = tonumber(contentData.gold56)
    						local moneyNum=G_getMoneyName(buyGold56)
		        			if buyGold56 and buyGold56 > 0 then
                                emailData[etype][k].content=getlocal("ac_lhlj_czlb_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold57 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold57 = tonumber(contentData.gold57)
    						local moneyNum=G_getMoneyName(buyGold57)
		        			if buyGold57 and buyGold57 > 0 then
                                emailData[etype][k].content=getlocal("ac_lhlj_056_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold58 then
							local buyGold = tonumber(contentData.gold)
                            local buyGold58 = tonumber(contentData.gold58)
    						local moneyNum=G_getMoneyName(buyGold58)
		        			if buyGold58 and buyGold58 > 0 then
                                emailData[etype][k].content=getlocal("ac_yxzhq_email_desc",{moneyNum})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold60 then
							local buyGold60 = tonumber(contentData.gold60)
		        			if buyGold60 and buyGold60 > 0 then
		        				local moneyNum,mType = G_getMoneyName(buyGold60)
            					local needStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
                                emailData[etype][k].content=getlocal("ac_double12_email_desc",{needStr})
							end
						elseif etype==1 and type(contentData)=="table" and contentData.gold9999 then
							local strTb=Split(contentData.gold9999,"_")
							if strTb == nil or SizeOfTable(strTb) < 2 then
								strTb = Split(contentData.gold9999,",")
							end
    						local payId = tonumber(strTb[1])
    						local costNum = G_getMoneyName(tonumber(strTb[2]))
							if payId == 66 then
								local cfg = tonumber(contentData.cfg)
								if cfg == 2 then
									emailData[etype][k].content = getlocal("ac_qmngy_email_desc_v2",{costNum})
								elseif cfg == 3 then
									emailData[etype][k].content = getlocal("ac_qmngy_email_desc_v3",{costNum})
								else
									emailData[etype][k].content = getlocal("ac_email_pay_desc_66",{costNum})
								end
							else
		        				emailData[etype][k].content = getlocal("ac_email_pay_desc_"..strTb[1],{costNum})
		        				if contentData.product_name then
		        					emailData[etype][k].content = getlocal("ac_email_pay_desc_"..strTb[1],{contentData.product_name, costNum})
		        				end
		        			end
			        	elseif etype==1 and type(contentData)=="table" and contentData.gold then
                            local buyGold = tonumber(contentData.gold)
                            local buyGold2 = tonumber(contentData.gold2)
		        			if buyGold and buyGold > 0 then
                                emailData[etype][k].content=getlocal("recharge_email_content",{buyGold})
                            end
                            if buyGold2 and buyGold2 > 0 then
                            	require "luascript/script/config/gameconfig/dylbCfg"
                                emailData[etype][k].content=getlocal("ac_subscribe_email_desc",{dylbCfg.giftList[1].showValue, dylbCfg.giftList[1].days})
		        			end
			        	elseif etype==1 and tostring(sender)=="1" and type(contentData)=="table" then
			        		emailData[etype][k].content=self:formatAllianceContent(contentData,data)
			        	elseif etype == 1 and sender == 0 then
			        	    emailData[etype][k].content=G_getMsgByLanguage(contentData)
			        	else
			        		emailData[etype][k].content=contentData
						end
					end
				end
			end
		end
	end
end

function emailVoApi:getReport(rid)
	local report=reportVoApi:getReport(rid)
	if report then
		return report
	end
	return {}
end

function emailVoApi:hasMore(type)
	local emailData={self.receive,self.report,self.send}
	local isHas=emailData[type].isHas
	return isHas
end

function emailVoApi:isAttacker(report,playerName)
	local isAttacker=false
	if report~=nil and report.type==1 then
		if report.attacker~=nil then
			if armyGatherVoApi:checkCanGather(report.islandType) == true then
				isAttacker=true
			else
				if playerName~=nil then
					if tonumber(report.attacker.id)~= 0 and tonumber(playerName) == tonumber(report.attacker.id) then--如果这里传的是玩家uID
					    isAttacker = true
					elseif tostring(playerName)==tostring(report.attacker.name) then
						isAttacker=true
					end
				elseif playerVoApi:getUid()==tonumber(report.attacker.id) then
					isAttacker=true
				end
			end
		end
	end
	return isAttacker
end

function emailVoApi:isShowAccessory(report)
	if base.ifAccessoryOpen==1 and report and report.islandType and (report.islandType==6 or (report.islandType~=6 and report.islandOwner and report.islandOwner>0)) then
		return true
	end
	return false
end

function emailVoApi:isShowHero(report)
	if base.heroSwitch==1 then
		return true
	end
	return false
end

--是否在邮件面板显示超级装备信息
function emailVoApi:isShowSuperEquip(report)
	if base.superEquipSwitch==1 and report.superEquip ~= nil and SizeOfTable(report.superEquip) == 2 and (report.superEquip[1] ~= 0 or report.superEquip[2] ~= 0) then
		return true
	end
	return false
end

function emailVoApi:setIsReward(type,eid)
	if type and eid then
		local emailData={self.receive.mails,self.report.mails,self.send.mails}
		for k,v in pairs(emailData[type]) do
		    if tostring(eid)==tostring(v.eid) then
				v.isReward=1
			end
		end
	end
end

-------------**********强烈注意**********-------------
-- 此方法参数顺序与坦克风云的顺序不一致，合代码需要仔细校验
-----------------------------------------------------
--titleStr：邮件标题，receiver：收件人，theme：邮件主题，receiverUId：收件者UId，headlinesData：头条数据
function emailVoApi:showWriteEmailDialog(layerNum,titleStr,receiver,theme,isAllianceEmail,receiverUId,headlinesData)
    -- if isCheck==nil then
    --     isCheck=false
    -- end
    if isAllianceEmail==nil then
        isAllianceEmail=false
    end
    -- if isCheck==false then--and self:canSendEmail(layerNum)==false then
    --     do return end
    -- end
    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
    local td=emailDetailDialog:new(layerNum,nil,nil,receiver,theme,nil,nil,isAllianceEmail,receiverUId,headlinesData)
    local nc={}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,titleStr,false,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function emailVoApi:getWC_content(contentStr)
	local strTb=Split(contentStr,"_")
	local resultTb=Split(strTb[1],",")
	local selfTb=Split(strTb[2],",")
	local content=""
	local len1=#resultTb
	local len2=#selfTb
	local function getDH(idx)
		if idx<len2 then
			return getlocal(selfTb[idx])..", "
		elseif idx==len2 then
			return getlocal(selfTb[idx])
		else
			return ""
		end
	end
	if len1==4 then
		local nameStr1=getlocal(resultTb[1])..", "..
							getlocal(resultTb[2])..", "..
							getlocal(resultTb[3])..", "..
							getlocal(resultTb[4])

		if selfTb[1] and selfTb[1]~="" then
			local nameStr2=getDH(1)..getDH(2)..getDH(3)..getDH(4)
			content=getlocal("ac_wcguess_email_content2",{nameStr1,nameStr2})
		else
			content=getlocal("ac_wcguess_email_content3",{nameStr1})
		end
	elseif len1==2 then
		local nameStr1=getlocal(resultTb[1])..", "..getlocal(resultTb[2])
		if selfTb[1] and selfTb[1]~="" then
			local nameStr2=getDH(1)..getDH(2)
			content=getlocal("ac_wcguess_email_content4",{nameStr1,nameStr2})
		else
			content=getlocal("ac_wcguess_email_content5",{nameStr1})
		end
	elseif len1==1 then
		local nameStr=getlocal(resultTb[1])
		if selfTb[1] and selfTb[1]~="" then
			content=getlocal("ac_wcguess_email_content6",{nameStr})
		else
			content=getlocal("ac_wcguess_email_content7",{nameStr})
		end
	end
	return content
end

--------- 以下 奖励邮件一键领取相关 ---------
-- 设置所有邮件已领取
function emailVoApi:setIsRewardAll(type)
	local emailData={self.receive.mails,self.report.mails,self.send.mails}
	for k,v in pairs(emailData[type]) do
		if v.gift >= 1 and v.isReward ~= 1 then
			v.isReward = 1
			v.isRead = 1
			self:setHasUnread(type)
		end
	end
end

-- 获取是否可以一键领取状态
function emailVoApi:getReadedAllFlag(type)
	local flag = 0
	if type==1 then
		flag = self.receive.readedAllFlag
	end
	return flag
end

function emailVoApi:setReadedAllFlag(type,flag)
	if type==1 then
		self.receive.readedAllFlag = flag
	end
end

-- 格式化一键删除和领取按钮状态
function emailVoApi:formatAutoDeleteAndReceive(data)
	if data~=nil then
        local tempType = data.type
        local tempFlag = data.flag or 0
        local tempMc = data.mc or 0

		self:setReadedAllFlag(tempType, tempFlag)
		self:setCanDeleteStateByType(tempType, tempMc)
	end
end

-- 获得邮件和报告可删除状态
function emailVoApi:getCanDeleteStateByType(type)
	local mc = 0
	local emails=self:getDataByType(type)

	if emails.mc then
		mc = emails.mc
	end

	return mc
end

-- 设置邮件和报告可删除状态
function emailVoApi:setCanDeleteStateByType(type, state)
	local emails=self:getDataByType(type)
	if(emails and emails.mc)then
		emails.mc = state
	end
end
--------- 以上 奖励邮件一键领取相关 ---------

--获取聊天界面玩家分享的战报信息
function emailVoApi:getSharedReportVo(data,eid,time)
	local reportType,data = self:formatReport(data,eid,time)
	
	local resource={}
	local helpDefender=""
	if data.resource then
		resource=data.resource
	end
	if data.helpDefender then
		helpDefender=data.helpDefender
	end

	local award={}
	local lostShip={}
	local credit=0
	if data.award then
		award=data.award
	end
	if data.lostShip then
		lostShip=data.lostShip
	end
	if data.credit then
		credit=data.credit
	end
	
	if award and data.islandType and data.islandType~=7 and data.islandType~=8 then
		for k,v in pairs(award) do
			if v and v.id and v.name then
				if v.id==20 then
					local evo=emailVoApi:getEmailByEid(2,data.rid)
					if evo and evo.isRead==0 then
						-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage4",{playerVoApi:getPlayerName(),v.name}))
						local pid="p"..v.id
						local prop=propCfg[pid]
						local nameData={key=prop.name,param={}}
						local message={key="chatSystemMessage4",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
        				chatVoApi:sendSystemMessage(message)
					end
				end
			end
		end
	end
    
    local vo = battleReportVo:new()
	vo:initWithData(data.rid,data.type,data.islandType,data.attacker,data.defender,data.place,data.level,data.time,data.islandOwner,data.isVictory,award,resource,lostShip,credit,helpDefender,data.report,data.attackerPlace,data.accessory,data.aLandform,data.dLandform,data.acaward,data.rp,data.hero,data.cityBoom,data.fromWay,data.superEquip,data.goldMineLv,data.disappearTime,data.pic,data.rebel,data.battleRichLevel,data.domainType,data.domainBuildDura,data.plane,data.aitroops,nil,data.gatherDamageId)
    if data.heroTrialData then--添加名将寻访战报数据
        vo:initWithData2(data.heroTrialData)
    end
    vo:initWithData3(data.armor,data.alienWeapon,data.dmginfo,data.helpDefenderInfo,data.bdrate,data.badge,data.invader,data.omegaBoss,data.zjgxS20LoseRate,data.ylbdMonster)
	return vo

end

function emailVoApi:getSharedReport(reportId,userId,callBack)
	local function readEmailCallback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true and sData and sData.data and sData.data.msg then
			local data=sData.data.msg
	        if data and data.eid and data.type and tonumber(data.type) == 2 then
				local report = self:getSharedReportVo(data.content,tonumber(data.eid),tonumber(data.ts))
				if report~=nil and callBack then
					local reportData={}
					for k,v in pairs(report) do
						if k=="resource" then
							local resData={u={}}
							if v and SizeOfTable(v)>0 then
								local index1,index2,index3=1,1,1
								for m,n in pairs(v) do
									if n.type=="u" then
										if resData.u[index1]==nil then
											resData.u[index1]={}
										end
										resData.u[index1][n.key]=n.num
										index1=index1+1
									elseif n.type=="r" then
										if resData.r==nil then
											resData.r={}
										end
										if resData.r[index2]==nil then
											resData.r[index2]={}
										end
										resData.r[index2][n.key]=n.num
										index2=index2+1
									elseif n.type=="ad" then
										if resData.ad==nil then
											resData.ad={}
										end
										if resData.ad[index3]==nil then
											resData.ad[index3]={}
										end
										resData.ad[index3][n.key]=n.num
										index3=index3+1
									end
								end
							end
							reportData[k]=resData
						elseif k=="award" then
							reportData[k]={}
							if report.islandType==7 then
								reportData[k]=report.award
							else
								if report.report and report.report.r and type(report.report.r)=="table" then
									reportData[k]=report.report.r
								end
							end
						elseif k=="lostShip" then
							local defLost={o={}}
							local attLost={o={}}
							local attTotal={o={}}
							local defTotal={o={}}
							if v and v.defenderLost then
								for m,n in pairs(v.defenderLost) do
									if defLost.o[m]==nil then
										defLost.o[m]={}
									end
									defLost.o[m][n.key]=n.num
								end
							end
							if v and v.attackerLost then
								for m,n in pairs(v.attackerLost) do
									attLost.o[m]={}
									if attLost.o[m]==nil then
										attLost.o[m]={}
									end
									attLost.o[m][n.key]=n.num
								end
							end
							if v and v.attackerTotal then
								for m,n in pairs(v.attackerTotal) do
									attTotal.o[m]={}
									if attTotal.o[m]==nil then
										attTotal.o[m]={}
									end
									attTotal.o[m][n.key]=n.num
								end
							end
							if v and v.defenderTotal then
								for m,n in pairs(v.defenderTotal) do
									defTotal.o[m]={}
									if defTotal.o[m]==nil then
										defTotal.o[m]={}
									end
									defTotal.o[m][n.key]=n.num
								end
							end
							reportData[k]={}
							reportData[k]["defenderLost"]=defLost
							reportData[k]["attackerLost"]=attLost
							reportData[k]["attackerTotal"]=attTotal
							reportData[k]["defenderTotal"]=defTotal
						else
							reportData[k]=v
						end
					end
					callBack(reportData)
				end
	        end
		end
	end
	socketHelper:readSharedReport(2,reportId,userId,readEmailCallback)
end


function emailVoApi:showMainDialog(layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/emailDialog/emailDialog"
	local td=emailDialog:new(tabIdx)
	local tbArr={getlocal("email_email"),getlocal("email_report"),getlocal("email_send")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("email_title"),true,layerNum)
	if tabIdx then
		td:tabClick(tabIdx)
		td:tabClickColor(tabIdx)
	end
	sceneGame:addChild(dialog,layerNum)
end
