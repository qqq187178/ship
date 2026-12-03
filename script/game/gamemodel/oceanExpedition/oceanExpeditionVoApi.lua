if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
	require "luascript/script/config/gameconfig/oceanExpeditionDerCfg"
else
	require "luascript/script/config/gameconfig/oceanExpeditionCfg"
end
require "luascript/script/game/gamemodel/oceanExpedition/oceanExpeditionTeamFlagVoApi"

-- 超时空补给舰
oceanExpeditionVoApi=
{	
	troopType = 41, -- 部队type
	formationPos = {
        { ccp(97.5, 116),ccp(175.5, 75),ccp(254.5, 34),ccp(385.5, 116),ccp(463.5, 75),ccp(542.5, 34), },
        { ccp(97.5, 34),ccp(176.5, 75),ccp(254.5, 116),ccp(385.5, 34),ccp(464.5, 75),ccp(542.5, 116), },
        { ccp(94.5, 35),ccp(171.5, 74),ccp(247.5, 113),ccp(393.5, 114),ccp(469.5, 75),ccp(546.5, 36), },
        { ccp(94.5, 114),ccp(171.5, 75),ccp(247.5, 36),ccp(393.5, 35),ccp(469.5, 74),ccp(546.5, 113), },
        { ccp(93.5, 52),ccp(184.5, 97),ccp(275.5, 52),ccp(365.5, 97),ccp(456.5, 52),ccp(547.5, 97), },
    }, -- 阵型坐标

    initFlag = false, -- 数据初始化标记
	initTime = 0, -- 初始化时间戳
	st = 0, -- 活动开始时间
	et = 0, -- 活动结束时间
	matchId = 0, -- 赛场id
	serverList = nil, -- 参赛服务器列表
	serverNum = 0,
	scheduleList = nil, -- 对阵列表
	memberList = nil, -- 本服成员列表
	rankList = nil, -- 所有服排行榜
	applyList = {}, -- 当前竞选列表 1=元帅 2=队长 3=报名列表 4=服内参赛成员
	teamList = nil, -- 本服战队
	formationId = 1, -- 阵型id
	teamIdxTb = {0,1,2,3,4,5}, -- 队伍顺序列表
	signUpStatus = 0, -- 是否报名 0=未报名 1=元帅，2=队长，3=小喽啰
	canMaster = 0, -- 有没有资格参加竞选
	job = 0 , -- 当前职业  1=元帅 2=队长 3=小喽啰
	teamId = 100, -- 队伍id 0=元帅
	applyTeamId = {}, -- 当前申请的队伍id
	socore = 0, -- 当前积分
	feats = 0, -- 当前功绩
	morale = 0, -- 当前士气值
	moraleLv = 0, -- 当前士气等级
	moraleMax = 0, -- 当前士气最大值
	myMorale = 0, -- 我贡献的士气
	battleDayNum = 3, -- 默认战斗天数为3
	shopBuyNum = {}, -- 商店已经购买次数
	battlingData = nil, -- 战场中数据
	myReportData = nil, -- 我的战报
	masterInfo = nil, -- 本服元帅数据
	masterBuff = nil, -- 元帅buff
	teamBuff = {}, -- 队长buff
	masterLabelTime = 0, -- 我是伟大领袖
	masterSet = {}, -- 伟大领袖特权开关
	masterLoginFlag = 0, -- 元帅登陆提醒标记
	outTick = 100, -- 在哪一轮被淘汰
	fscore = 0, -- 献花获得的积分
	otherHeroList = nil, -- 别人部队的将领数据，临时使用

	crossServerIp = "", -- 跨服机器ip地址
}

function oceanExpeditionVoApi:clear()
	
	self.initFlag = false -- 数据初始化标记
	self.initTime = 0 -- 初始化时间戳

	self.st = 0 -- 活动开始时间
	self.et = 0 -- 活动结束时间
	self.matchId = 0 -- 赛场id
	self.serverList = nil -- 参赛服务器列表
	self.serverNum = 0
	self.scheduleList = nil -- 对阵列表
	self.memberList = nil -- 本服成员列表
	self.rankList = nil -- 所有服排行榜
	self.applyList = {} -- 当前竞选列表 1=元帅 2=队长 3=报名列表 4=服内参赛成员
	self.teamList = nil -- 本服战队
	self.formationId = 1 -- 阵型id
	self.teamIdxTb = {0,1,2,3,4,5} -- 队伍顺序列表

	self.signUpStatus = 0 -- 是否报名 0=未报名 1=元帅，2=队长，3=小喽啰
	self.canMaster = 0 -- 有没有资格参加竞选
	self.job = 0 -- 当前职业  1=元帅 2=队长 3=小喽啰
	self.teamId = 100 -- 队伍id 0=元帅
	self.applyTeamId = {} -- 当前申请的队伍id
	self.socore = 0 -- 当前积分
	self.feats = 0 -- 当前功绩
	self.morale = 0
	self.moraleLv = 0
	self.moraleMax = 0
	self.myMorale = 0
	self.battleDayNum = 3
	self.shopBuyNum = {}
	self.battlingData = nil
	self.myReportData = nil
	self.masterInfo = nil
	self.masterBuff = nil
	self.teamBuff = {}
	self.masterLabelTime = 0
	self.masterSet = {} 
	self.masterLoginFlag = 0
	self.outTick = 100
	self.fscore = 0
	self.otherHeroList = nil
	self.crossServerIp = ""
end

function oceanExpeditionVoApi:resetTeamData()
	self.teamList = nil
end

function oceanExpeditionVoApi:getPermitLevel()
	local permitLevel = oceanExpeditionCfg.levelLimit or 40
	return permitLevel
end

function oceanExpeditionVoApi:getMarLimitParam()
	return {oceanExpeditionCfg.marLimit, oceanExpeditionCfg.marChoosePoint}
end

function oceanExpeditionVoApi:getTlLimit()
	return oceanExpeditionCfg.tlLimit
end

function oceanExpeditionVoApi:getformationLen()
	return SizeOfTable(oceanExpeditionCfg.formation)
end

--每个服务器最大参赛人数
function oceanExpeditionVoApi:getApplyMax()
	return oceanExpeditionCfg.tlNum * oceanExpeditionCfg.tpNum + 1
end

function oceanExpeditionVoApi:checkOpen()
	local st,et = self:getTime()
	if base.serverTime>=st and base.serverTime<=et then
		return true
	else
		return false
	end
end

-- 获取起始结束时间
function oceanExpeditionVoApi:getTime()
    return self.st,self.et
end

-- 同步数据
function oceanExpeditionVoApi:formatData(data)

	self.initFlag = true
	self.initTime = base.serverTime

	self.applyList = {}
	self.rankList = nil

	if data then

		if data.pubinfo then

			local pData = data.pubinfo

			if pData.st then
				self.st = tonumber(pData.st)
			end

			if pData.st then
				self.et = tonumber(pData.et)
			end

			if pData.bid then
				self.matchId = tonumber(pData.bid)
			end

			if pData.servers then
				-- 参赛服务器列表
				self.serverList = pData.servers
				-- 确定最大服务器数量
				local num = SizeOfTable(self.serverList)
				if num>4 then
					self.serverNum = 8
					self.battleDayNum = 3
				elseif num>2 then
					self.serverNum = 4
					self.battleDayNum = 2
				else
					self.serverNum = 2
					self.battleDayNum = 1
				end
			end

			if pData.crossIp then
				self.crossServerIp = pData.crossIp
			else
				self.crossServerIp = base.serverIp
			end

			if pData.info then
				local formationData = pData.info.formation
				if formationData then
					for k,v in pairs(formationData) do
						if k==1 then
							self.formationId = v
						elseif k>1 then
							self.teamIdxTb[k-1] = v
						end
					end
				end
			end

			if pData.morale then
				self.morale = pData.morale

				for k,v in pairs(oceanExpeditionCfg.morale.moralereward.exp) do
					if self.morale>=v then
						self.moraleLv = k
						self.moraleMax = v
					else
						self.moraleMax = v
						do break end
					end
				end
			end

			if pData.minfo then
				self.masterInfo = pData.minfo
			end
		end

		if data.oceaninfo then

			local oData = data.oceaninfo

			-- 报名状态
			if oData.signUpStatus then
				self.signUpStatus = tonumber(oData.signUpStatus)
			end

			-- 竞选资格
			if oData.canMaster then
				self.canMaster = tonumber(oData.canMaster)
			end

			-- 职位
			if oData.job then
				self.job = tonumber(oData.job)
			end

			-- 队伍id
			if oData.tid then
				self.teamId = tonumber(oData.tid)
				-- 队伍id为0，但不是元帅，则队伍id为100，未加入任何队伍
				if self.teamId==0 and self.job~=1 then
					self.teamId = 100
				end
			end

			-- 积分
			if oData.score then
				self.score = tonumber(oData.score)
			end

			-- 献花所获得积分
			if oData.fscore then
				self.fscore = tonumber(oData.fscore)
			end

			-- 功绩
			if oData.feats then
				self.feats = tonumber(oData.feats)
			end

			-- 我贡献的士气
			if oData.morale then
				self.myMorale = tonumber(oData.morale)
			end

			-- 当前申请的队伍
			if oData.appteam then
				self.applyTeamId = oData.appteam
			end

			-- 已设置的部队
			if oData.info then
				-- 更新舰队信息
				if oData.info.troops then
					for kk,vv in pairs(oData.info.troops) do
		                if vv and vv[1] and vv[2] then
		                    local id=(tonumber(vv[1]) or tonumber(RemoveFirstChar(vv[1])))
		                    local num=tonumber(vv[2])
		                    tankVoApi:setTanksByType(self.troopType,kk,id,num)
		                else
		                    tankVoApi:deleteTanksTbByType(self.troopType,kk)
		                end
		            end
				end
				-- 更新将领信息
				if oData.info.hero then
					heroVoApi:setOceanExpeditionHeroList(oData.info.hero)
				end
				-- 更新超级装备信息
				if oData.info.equip then
					superEquipVoApi:setBattleEquip(self.troopType,oData.info.equip)
				end
				-- 更新飞机
				if oData.info.plane then
		            planeVoApi:setBattleEquip(self.troopType,oData.info.plane)
		        end
		        -- 更新超级装备信息
				if oData.info.sequipSkill then
					redEquipVoApi:setBattleEquipSkill(self.troopType,oData.info.sequipSkill)
				end
				-- ai
				if oData.info.aitroops then
					AITroopsFleetVoApi:setAITroopsByType(self.troopType,oData.info.aitroops)
				end
				GF_setTroops(self.troopType,oData.info)
			end

			-- 商店已经购买次数
			if oData.shop then
				self.shopBuyNum = oData.shop
			end
		end

		if data.schedule then
			self.scheduleList = data.schedule
			for k,v in pairs(self.scheduleList) do
				for kk,vv in pairs(v) do
					if vv==base.curZoneID then
						self.outTick = k
					end
				end
			end
		end
	end
end

-- 初始化数据
function oceanExpeditionVoApi:initData(callBack)
	local function initCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			-- 重置队伍数据，防止数据刷新太慢
			self:resetTeamData()
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionInit(initCallBack)
end

-- 报名
function oceanExpeditionVoApi:signUp(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionSign(requestCallBack)
end

-- 竞选元帅
function oceanExpeditionVoApi:requestMaster(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionMaster(requestCallBack)
end

-- 申请队长
function oceanExpeditionVoApi:requestTeamLeader(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionTeamLeader(requestCallBack)
end

-- 竞选列表
function oceanExpeditionVoApi:requestApplyInfoList(callBack,act)
	if self.applyList[act]==nil then
		local function requestCallBack(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData.data.list then
					self.applyList[act] = sData.data.list
				end
				if callBack then
					callBack()
				end
			end
		end
		socketHelper:oceanExpeditionMemberList(requestCallBack,act)
	else
		if callBack then
			callBack()
		end
	end
end

-- 取消竞选
function oceanExpeditionVoApi:requestCancelMaster(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			-- 重置竞选状态
			self.signUpStatus = 3
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionMasterCancel(requestCallBack,self:getSignUpStatus())
end

-- 保存阵型
function oceanExpeditionVoApi:requestSaveFormation(callBack,formationId,teamIdxTb)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:setFormationId(formationId)
			self:setTeamIdxTb(teamIdxTb)
			if callBack then
				callBack()
			end
		end
	end
	local params = {formationId}
	for k,v in pairs(teamIdxTb) do
		table.insert(params,v)
	end
	socketHelper:oceanExpeditionFormationSave(requestCallBack,params)
end

-- 保存出战顺序
function oceanExpeditionVoApi:requestSaveMemberBattleIdx(callBack,idxTb)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:resetTeamData()
			if callBack then
				callBack()
			end
		end
	end
	local members = {}
	for k,v in pairs(idxTb) do
		table.insert(members,v[7])
	end
	local params = {playerVoApi:getUid(),members}
	socketHelper:oceanExpeditionSaveMemberBattleIdx(requestCallBack,params)
end

-- 设置部队
function oceanExpeditionVoApi:requestSaveTroops(callBack,fleetinfo,hero,equip,plane,heroList,equipSkillStr,at)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
		
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionSaveTroops(requestCallBack,fleetinfo,hero,equip,plane,heroList,equipSkillStr,at)
end

-- 对阵列表 赛程
-- function oceanExpeditionVoApi:requestGetScheduler(callBack,bid)
-- 	local function requestCallBack(fn,data)
-- 		local ret,sData = base:checkServerData(data)
-- 		if ret==true then
-- 			if sData.data.schedule and SizeOfTable(sData.data.schedule)>0 then
-- 				self.scheduleList = sData.data.schedule
-- 			end
-- 			if callBack then
-- 				callBack()
-- 			end
-- 		end
-- 	end
-- 	socketHelper:oceanExpeditionScheduler(requestCallBack,oceanExpeditionVoApi:getBid())
-- end

-- 助威献花
function oceanExpeditionVoApi:requestCheerFlowers(callBack,selectNum,costGems)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then

			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionCheerFlowers(requestCallBack,selectNum,costGems,self.matchId)
end

-- 本服战队数据
function oceanExpeditionVoApi:requestMyServerTeams(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.corps then
				self.teamList = sData.data.corps
				if self.teamList[1] then
					table.remove(self.teamList,1)
				end
			end
			-- 元帅buff
			if sData.data.battr then
				self.masterBuff = sData.data.battr
			end
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionMyServerTeams(requestCallBack,self.matchId)
end

-- 我的队伍数据
function oceanExpeditionVoApi:requestMyTeamInfo(callBack,tid)
	if self.teamList==nil then
		self.teamList = {}
	end
	if self.teamList[tid]==nil then
		self.teamList[tid] = {}
	end
	if self.teamList[tid][4]==nil then
		local function requestCallBack(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				if sData.data then
					self.teamList[tid][4] = sData.data
					if self.teamId==tid then
						oceanExpeditionTeamFlagVoApi:setFlagType(self.teamList[tid][4].flag)
					end
				end
				-- 元帅buff
				if sData.data.battr then
					self.teamBuff[tid] = sData.data.battr
				end
				if callBack then
					callBack()
				end
			end
		end
		socketHelper:oceanExpeditionMyTeamInfo(requestCallBack,self.matchId,tid)
	else
		if callBack then
			callBack()
		end
	end
end

-- 我的队伍设置旗帜
function oceanExpeditionVoApi:requestSetMyTeamFlag(callBack,flagTb)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:setMyTeamFlag(flagTb)
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionSetFlag(requestCallBack,flagTb)
end

-- 申请队伍
function oceanExpeditionVoApi:requestApplyTeam(callBack,tid)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local needClose = nil 
			if sData.data.join==1 then
				self.teamId = tid
				self:resetTeamData()
				needClose = true
			else
				self.applyTeamId[tid] = 1
			end
			if callBack then
				callBack(needClose)
			end
		end
	end
	socketHelper:oceanExpeditionApplyTeam(requestCallBack,tid)
end

-- 退出队伍
function oceanExpeditionVoApi:requestQuitTeam(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self.applyTeamId = {} -- 没有申请任何队伍
			self.teamId = 100 -- 没有队伍
			self:resetTeamData()
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionQuitTeam(requestCallBack)
end

-- 申请列表
function oceanExpeditionVoApi:requestApplyTeamList(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local list = sData.data.applist
			if callBack then
				callBack(list)
			end
		end
	end
	socketHelper:oceanExpeditionApplyTeamList(requestCallBack)
end

-- 通过申请入队
function oceanExpeditionVoApi:requestPassApplyTeam(callBack,id)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local list = sData.data.applist
			if sData.data.addmem then
				for k,v in pairs(sData.data.addmem) do
					self:addMemberToMyTeam(v)
				end
			end
			if callBack then
				callBack(list)
			end
		end
	end
	socketHelper:oceanExpeditionPassApplyTeam(requestCallBack,id)
end

-- 拒绝申请入队
function oceanExpeditionVoApi:requestRefuseApplyTeam(callBack,id)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local list = sData.data.applist
			if callBack then
				callBack(list)
			end
		end
	end
	socketHelper:oceanExpeditionRefuseApplyTeam(requestCallBack,id)
end

-- 通过全部申请入队
function oceanExpeditionVoApi:requestPassApplyTeamOneKey(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local list = sData.data.applist
			if sData.data.addmem then
				for k,v in pairs(sData.data.addmem) do
					self:addMemberToMyTeam(v)
				end
			end
			if callBack then
				callBack(list)
			end
		end
	end
	socketHelper:oceanExpeditionPassApplyTeamOneKey(requestCallBack)
end

-- 拒绝全部申请入队
function oceanExpeditionVoApi:requestRefuseApplyTeamOneKey(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local list = sData.data.applist
			if callBack then
				callBack(list)
			end
		end
	end
	socketHelper:oceanExpeditionRefuseApplyTeamOneKey(requestCallBack)
end

-- 队长移除队员
function oceanExpeditionVoApi:requestRemoveMember(callBack,tid,uid)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			self:removeTeamMemberByUid(tid,uid)
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:oceanExpeditionRemoveMember(requestCallBack,uid)
end

-- 查看队员部队信息
function oceanExpeditionVoApi:requestMemberTroopInfo(callBack,tid,uid,isApply)
	if oceanExpeditionVoApi:getMemberTroopInfo(tid,uid)==nil or isApply==true then
		local function requestCallBack(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret==true then
				local list = nil
				if sData.data.troopInfo then
					local troop = sData.data.troopInfo
					-- 格式处理一下
					if troop.troops then
						for k,v in pairs(troop.troops) do
							if v[1] and type(v[1])=="string" then
								troop.troops[k][1] = tonumber(RemoveFirstChar(v[1]))
							end
						end
					end
					if isApply==true then
						list = troop
					else
						self:updateMemberTroopInfo(tid,uid,troop)
					end
				end
				if callBack then
					callBack(list)
				end
			end
		end
		socketHelper:oceanExpeditionMemberTroopInfo(requestCallBack,self.matchId,uid)
	else
		if callBack then
			callBack()
		end
	end
end

-- 兑换商品
function oceanExpeditionVoApi:requestShopBuy(callBack,id,sid,num,score)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			local reward = nil
			if sData.data.reward then
				reward = FormatItem(sData.data.reward)
			end
			if callBack then
				callBack(reward)
			end
		end
	end
	socketHelper:oceanExpeditionShopBuy(requestCallBack,id,sid,num,score)
end

-- 请求战斗结果(服对服)
function oceanExpeditionVoApi:requestServerBattleResult(callBack,round,pos)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/teamRecord"
	local reqStr="bid="..self:getBid().."&round="..round.."&pos="..pos
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),round=round,pos=pos}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	-- print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		G_dayin(retData)
			if callBack then
				callBack(retData.data)
			end
		end
    end
end

-- 请求战斗结果(队对队)
function oceanExpeditionVoApi:requestTeamBattleResult(callBack,round,server1,server2,team1,team2)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/battleLog"
	local reqStr="bid="..self:getBid().."&round="..round.."&zid1="..server1.."&zid2="..server2.."&tid1="..team1.."&tid2="..team2
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),round=round,zid1=server1,zid2=server2,tid1=team1,tid2=team2}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	-- print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		G_dayin(retData)
			if callBack then
				callBack(retData.data,retData.flags)
			end
		end
    end
end

-- 请求战斗动画数据（人对人）
function oceanExpeditionVoApi:requestPersonBattleData(callBack,rid)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/detail"
	local reqStr="rid="..rid
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {rid=rid}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		G_dayin(retData)
			if callBack then
				local sData = {}
				sData.data = {}
				sData.data.report = retData.data.detail
				sData.isReport = true
				callBack(sData)
			end
		end
    end
end

-- 请求战场中数据
function oceanExpeditionVoApi:requestBattleGroundData(callBack,roundIdx,serverId)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/corpsRecord"
	local reqStr="bid="..self:getBid().."&round="..roundIdx.."&zid="..serverId
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),round=roundIdx,zid=serverId}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		self.battlingData = retData.data
			if callBack then
				callBack()
			end
		elseif retData.ret==-27503 then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage27503"),30)
			do return end
		end
    end
end

-- 请求战场中我的战报数据
function oceanExpeditionVoApi:requestBattleReportData(callBack,roundIdx)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/myBattleLog"
	local reqStr="bid="..self:getBid().."&round="..roundIdx.."&uid="..playerVoApi:getUid()
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),round=roundIdx,uid=playerVoApi:getUid()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		self.myReportData = retData.data
			if callBack then
				callBack()
			end
		end
    end
end

-- 请求所有服排行榜
function oceanExpeditionVoApi:requestFeatsRankData(callBack,roundIdx)
	-- http://192.168.8.205/tank-server/public/index.php/api/oceanexp/teamRecord?bid=b1&round=0&pos=1
	local httpUrl="http://"..self.crossServerIp.."/tank-server/public/index.php/api/oceanexp/featRankingList"
	local reqStr="bid="..self:getBid().."&round="..roundIdx.."&uid="..playerVoApi:getUid()
	print("httpUrl",httpUrl.."?"..reqStr)
	local reqTb = {bid=self:getBid(),round=roundIdx,uid=playerVoApi:getUid()}
	local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
	print(retStr)
    if(retStr~="")then
    	local retData=G_Json.decode(retStr)
    	if retData and retData.ret==0 then
    		if retData.data.list and SizeOfTable(retData.data.list)>0 then
	    		self.rankList = retData.data.list
	    	end
			if callBack then
				callBack()
			end
		end
    end
end

-- 主界面
function oceanExpeditionVoApi:showMainDialog(layerNum)
	print("showMainDialog 000")
	if self:checkOpen()==false then
		print("showMainDialog 111")
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		print("showMainDialog 222")
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),30)
		do return end
	end
	if self:getStatus()<0 then
		print("showMainDialog 333")
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_over"),30)
		do return end
	end
	local function shwoDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionDialog"
	    local td=oceanExpeditionDialog:new()
	    local tabStr = {getlocal("oceanExpedition_tab_1"),getlocal("serverwar_schedule"),getlocal("fleetCard")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("oceanExpedition_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:initData(shwoDialog)
end

-- 奖励界面
function oceanExpeditionVoApi:showRewardDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionRewardDialog"
    local td=oceanExpeditionRewardDialog:new()
    local tabStr = {getlocal("oceanExpedition_reward_tab_1"),getlocal("oceanExpedition_reward_tab_2"),getlocal("oceanExpedition_reward_tab_3")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("award"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 本服功绩榜
function oceanExpeditionVoApi:showFeatsDialog(layerNum)
	local function showDialog( ... )
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionFeatsDialog"
	    local td=oceanExpeditionFeatsDialog:new()
	    local tabStr = {getlocal("oceanExpedition_member_tab1"),getlocal("oceanExpedition_member_tab2")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("oceanExpedition_member"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if self.applyList[4]==nil then
		self:requestApplyInfoList(showDialog,4)
	else
		showDialog()
	end
end

-- 排行榜
function oceanExpeditionVoApi:showRankDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionRankDialog"
	    local td=oceanExpeditionRankDialog:new()
	    local tabStr = {getlocal("oceanExpedition_rank_tab1"),getlocal("oceanExpedition_rank_tab2"),getlocal("oceanExpedition_rank_tab3")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("rank"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	local roundIdx = self:getMatchRound()
	if self.rankList==nil and roundIdx>1 then
		self:requestFeatsRankData(showDialog,roundIdx-1)
	else
		showDialog()
	end
end

-- 竞选名单小面板
function oceanExpeditionVoApi:showApplyInfoSmallDialog(layerNum,parent,masterType)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionApplyInfoSD"
        local td=oceanExpeditionApplyInfoSD:new()
        td:init(layerNum,parent,masterType)
    end
    self:requestApplyInfoList(showDialog,masterType)
end

-- 元帅的本服队伍
function oceanExpeditionVoApi:showServerTeamsDialog(layerNum)
	local function showDialog()
        require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionTeamsDialog"
	    local td=oceanExpeditionTeamsDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_team_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    end
	if self.teamList==nil then
		self:requestMyServerTeams(showDialog)
	else
		showDialog()
	end
end

-- 队伍信息
function oceanExpeditionVoApi:showServerTeamInfoDialog(layerNum,teamId,loadPlist)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionTeamInfoDialog"
	    local td=oceanExpeditionTeamInfoDialog:new(teamId,loadPlist)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_manage_btn_2"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestMyTeamInfo(showDialog,teamId)
end

-- 修改阵型
function oceanExpeditionVoApi:showFormationDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionFormationDialog"
    local td=oceanExpeditionFormationDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_formation_change"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 修改队员出战顺序
function oceanExpeditionVoApi:showSetIndexDialog(layerNum)
	local teamId = self:getMyTeamId()
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionSetIndexDialog"
	    local td=oceanExpeditionSetIndexDialog:new(teamId)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_battle_idx"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestMyTeamInfo(showDialog,teamId)
end

-- 查看战场(备战)
function oceanExpeditionVoApi:showBattleWaitDialog(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionWaitBattleDialog"
    local td=oceanExpeditionWaitBattleDialog:new(parent)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_battle_title"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 查看战场(战斗中)
function oceanExpeditionVoApi:showBattleGroundDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionBattleDialog"
	    local td=oceanExpeditionBattleDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_battle_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if self.battlingData==nil then
		local roundIdx = self:getMatchRound()
		self:requestBattleGroundData(showDialog,roundIdx,base.curZoneID)
	else
		showDialog()
	end
end

-- 查看战报(战斗中)
function oceanExpeditionVoApi:showBattleReportDialog(layerNum,initData)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionBattleReportDialog"
	    local td=oceanExpeditionBattleReportDialog:new(initData)
	    local tabStr = {getlocal("oceanExpedition_report_tab1"),getlocal("oceanExpedition_report_tab2"),getlocal("oceanExpedition_report_tab3")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("fight_content_fight_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	if self.myReportData==nil then
		self:requestBattleReportData(showDialog,initData.round)
	else
		showDialog()
	end
end

-- 士气助威面板
function oceanExpeditionVoApi:showMoraleDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionMoraleDialog"
    local td=oceanExpeditionMoraleDialog:new()
    local tabStr = {getlocal("oceanExpedition_morale"),getlocal("oceanExpedition_cheer")}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("oceanExpedition_moraleTitle"),nil,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 远洋出征 选择数量小面板
function oceanExpeditionVoApi:showSelectNumSmallDialog(layerNum,parent,maxNum,callback,price,coinPic,coinNum)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionSelectNumSD"
	local sd=oceanExpeditionSelectNumSD:new()
	sd:init(layerNum,parent,maxNum,callback,price,coinPic,coinNum)
end

-- 申请队伍列表
function oceanExpeditionVoApi:showApplyTeamListSmallDialog(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionApplyTeamListSD"
        local td=oceanExpeditionApplyTeamListSD:new()
        td:init(layerNum,parent,list)
    end
    self:requestApplyTeamList(showDialog)
end

-- 显示队员部队信息
-- applyFlag：是否为正在申请的玩家
function oceanExpeditionVoApi:showMemberTroopDialog(layerNum,tid,uid,operateCallBack,applyFlag)
	local function showDialog(troop)
        require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionMemberTroopDialog"
	    local td=oceanExpeditionMemberTroopDialog:new(tid,uid,troop,operateCallBack,applyFlag)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceDomain_scout_troop_info"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    end
	self:requestMemberTroopInfo(showDialog,tid,uid,applyFlag)
end

-- 商店
function oceanExpeditionVoApi:showShopDialog(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionShopDialog"
	    local td=oceanExpeditionShopDialog:new()
	    local tabStr = {getlocal("oceanExpedition_shop_tab_1"),getlocal("oceanExpedition_shop_tab_2"),getlocal("oceanExpedition_shop_tab_3")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("oceanExpedition_shop_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData.data.score then
				self.score = sData.data.score
			end
		end
		showDialog()
	end
	socketHelper:oceanExpeditionShopInit(requestCallBack)
end

-- 战斗结果小面板
function oceanExpeditionVoApi:showServerResultSmallDialog(layerNum,parent,roundIdx,pos)
    local function showDialog(data)
        require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionBattleResultSD"
        local td=oceanExpeditionBattleResultSD:new()
        td:init(layerNum,parent,data,roundIdx)
    end
    self:requestServerBattleResult(showDialog,roundIdx,pos)
end

-- 队伍战斗结果面板
function oceanExpeditionVoApi:showTeamResultDialog(layerNum,roundIdx,server1,server2,teamData,loadPlist,showTurn)
	local function showDialog(data,flag)
		local logData = data
		if showTurn then
			logData = {}
			for k,v in pairs(data) do
				if v[4]==showTurn then
					table.insert(logData,v)
				end
			end
		end
		teamData[1][5] = server1
		teamData[2][5] = server2
		teamData[1][4] = flag[1]
		teamData[2][4] = flag[2]
		require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionTeamResultDialog"
	    local td=oceanExpeditionTeamResultDialog:new(teamData,logData,loadPlist)
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_battle_result"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:requestTeamBattleResult(showDialog,roundIdx,server1,server2,teamData[1][1],teamData[2][1])
end

-- 打开天梯帮助
function oceanExpeditionVoApi:openHelpDialog(layerNum,showType)
	require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionHelpDialog"
	local td=oceanExpeditionHelpDialog:new(showType)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- buff属性加成小面板
function oceanExpeditionVoApi:showBuffEffectSmallDialog(layerNum,parent,masterType,teamId)
    require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionBuffEffectSD"
    local td=oceanExpeditionBuffEffectSD:new()
    td:init(layerNum,parent,masterType,teamId)
end

-- 伟大领袖特权小面板
function oceanExpeditionVoApi:showMasterHappySmallDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionMasterHappySD"
    local td=oceanExpeditionMasterHappySD:new()
    td:init(layerNum)
end

-- 此次参赛服务器列表
function oceanExpeditionVoApi:getServerList()
	return self.serverList
end

-- 获取参赛服务器数量
function oceanExpeditionVoApi:getServerNum()
	return self.serverNum
end

-- 获取当前报名状态（报名期）
-- 0=未报名 大于0代表已报名 1=只能当队员 2=竞选队长 3=可可竞选元帅
function oceanExpeditionVoApi:getSignUpStatus()
	return self.signUpStatus
end

-- 获取竞选资格
function oceanExpeditionVoApi:getCanMaster()
	return self.canMaster
end

-- 获取自己的职位
function oceanExpeditionVoApi:getMyJob()
	return self.job
end

-- 自己是否为元帅
function oceanExpeditionVoApi:checkMeIsMaster()
	if self:getMyJob()==1 then
		return true
	else
		return false
	end
end

-- 自己是否为队长
function oceanExpeditionVoApi:checkMeIsTeamLeader()
	if self:getMyJob()==2 then
		return true
	else
		return false
	end
end

-- 获取自己的队伍id
function oceanExpeditionVoApi:getMyTeamId()
	return self.teamId
end

-- 获取当前状态
function oceanExpeditionVoApi:getStatus()

	local startTime,endTime = self:getTime()

	-- 未开放
	if base.serverTime<startTime or base.serverTime>endTime then
		return -1,0
	end

	-- 宣传时间结束
	local time1 = startTime+oceanExpeditionCfg.proTime*86400
	-- 报名时间结束（竞选元帅时间结束）
	local time2 = startTime+oceanExpeditionCfg.marTime*86400 - oceanExpeditionCfg.diffTime*60
	-- 元帅统计结束
	local time3 = time2 + oceanExpeditionCfg.diffTime*60
	-- 申请队长时间结束
	local time4 = startTime+oceanExpeditionCfg.tlTime*86400 - oceanExpeditionCfg.diffTime*60
	-- 队长统计结束
	local time5 = time4 + oceanExpeditionCfg.diffTime*60
	-- 队伍调整时间结束
	local time6 = startTime+oceanExpeditionCfg.tpTime*86400 - oceanExpeditionCfg.diffTime*60
	-- 队伍调整结算
	local time7 = time6 + oceanExpeditionCfg.diffTime*60
	-- 战斗期结束
	local time8 = time7 + (self.battleDayNum-1)*86400 + oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60 

	if base.serverTime>=startTime and base.serverTime<time1 then
		return 0,time1-base.serverTime  -- 宣传期
	elseif base.serverTime>=time1 and base.serverTime<time2 then
		return 1,time2-base.serverTime  -- 报名，竞选元帅
	elseif base.serverTime>=time2 and base.serverTime<time3 then
		return 2,time3-base.serverTime  -- 元帅统计
	elseif base.serverTime>=time3 and base.serverTime<time4 then
		return 3,time4-base.serverTime  -- 申请队长
	elseif base.serverTime>=time4 and base.serverTime<time5 then
		return 4,time5-base.serverTime  -- 队长统计
	elseif base.serverTime>=time5 and base.serverTime<time6 then
		return 5,time6-base.serverTime  -- 队伍调整期
	elseif base.serverTime>=time6 and base.serverTime<time7 then
		return 6,time7-base.serverTime  -- 队伍调整结算
	elseif base.serverTime>=time7 and base.serverTime<time8 then
		return 7,time8-base.serverTime  -- 战斗期
	else
		return 8,endTime-base.serverTime  -- 领奖期
	end
end

-- 当前是否正在进行战斗
function oceanExpeditionVoApi:checkIsFighting()
	for k=1,self.battleDayNum do
		local time1 = self.st + oceanExpeditionCfg.tpTime*86400 + (k-1)*86400 + oceanExpeditionCfg.matchTime[1][1]*3600 + oceanExpeditionCfg.matchTime[1][2]*60
		local time2 = self.st + oceanExpeditionCfg.tpTime*86400 + (k-1)*86400 + oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60
		if base.serverTime>=time1 and base.serverTime<=time2 then
			return true,time2-base.serverTime
		elseif base.serverTime<time1 then
			return false,time1-base.serverTime
		end
	end
	return false,999999,3
end

-- 获取当前赛程轮次
function oceanExpeditionVoApi:getMatchRound()
	local bRet = 1
	for k=1,self.battleDayNum do
		local time2 = self.st + oceanExpeditionCfg.tpTime*86400 + (k-1)*86400 + oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60
		if base.serverTime>time2 then
			bRet = bRet + 1
		end
	end
	return bRet
end

-- 获取对阵列表
function oceanExpeditionVoApi:getScheduleList()
	return self.scheduleList
end

-- 获取所有服排行数据
function oceanExpeditionVoApi:getServerRankList()
	return self.rankList
end

-- 获取竞选列表
function oceanExpeditionVoApi:getApplyInfoList(act)
	return self.applyList[act]
end

-- 设置起始结束时间
function oceanExpeditionVoApi:setTime(st,et)
	self.st = st
	self.et = et
	local bRet = 0
	if base.serverTime>=self.st and base.serverTime<=self.et then
		bRet = 1
	end
	return bRet
end

-- 获取阵型id
function oceanExpeditionVoApi:getFormationId()
	return self.formationId
end

-- 设置阵型id
function oceanExpeditionVoApi:setFormationId(id)
	self.formationId = id
end

-- 获取队伍阵型顺序列表
function oceanExpeditionVoApi:getTeamIdxTb()
	return self.teamIdxTb
end

-- 设置队伍阵型顺序列表
function oceanExpeditionVoApi:setTeamIdxTb(tb)
	self.teamIdxTb = tb
end

-- 获取阵型坐标
function oceanExpeditionVoApi:getFormationPos()
	return self.formationPos
end

-- 获取本服当前士气等级
function oceanExpeditionVoApi:getMyMoraleLv()
	return self.moraleLv
end

-- 获取本服当前士气与当前士气最大值
function oceanExpeditionVoApi:getMoraleNowAndMax()
	return self.morale,self.moraleMax
end

-- 获取先手值加成（所有人）（之前与下一级的）
function oceanExpeditionVoApi:getFirstValueNowAndNext()
	local nowValue = 0
	local nextValue = 0
	local moraleLv = self:getMyMoraleLv()
	if moraleLv>0 then
		nowValue = oceanExpeditionCfg.morale.moralereward.first[moraleLv]
	end
	nextValue = oceanExpeditionCfg.morale.moralereward.first[moraleLv+1] or oceanExpeditionCfg.morale.moralereward.first[moraleLv]
	return nowValue,nextValue
end

-- 获取属性效果加成（只有元帅的）（当前与下一级的）
function oceanExpeditionVoApi:getMoraleAttNowAndNext()
	local retTb = {}
	local moraleLv = self:getMyMoraleLv()
	local cfg = oceanExpeditionCfg.morale.moralereward.morAtt
	if moraleLv>0 then
		for k,v in pairs(cfg[moraleLv]) do
			local tb = {}
			tb.key = v[1]
			tb.now = v[2]
			tb.next = v[2]
			table.insert(retTb,tb)
		end
		if cfg[moraleLv+1] then
			for k,v in pairs(cfg[moraleLv+1]) do
				retTb[k].next = v[2]
			end
		end
	else
		for k,v in pairs(cfg[moraleLv+1]) do
			local tb = {}
			tb.key = v[1]
			tb.now = 0
			tb.next = v[2]
			table.insert(retTb,tb)
		end
	end
	return retTb
end

-- 我贡献的士气值
function oceanExpeditionVoApi:getMyPayMorale()
	return self.myMorale
end

-- 我当前剩余积分
function oceanExpeditionVoApi:getMyScore()
	return self.score
end

-- 我献花获得的积分
function oceanExpeditionVoApi:getMyFlowerScore()
	return self.fscore
end

-- 获取助威的活动时间
function oceanExpeditionVoApi:getCheerTime()
	local startTime,endTime = self:getTime()
    startTime = startTime + oceanExpeditionCfg.proTime*86400
    endTime =  startTime+(oceanExpeditionCfg.tpTime-1)*86400
    return startTime,endTime
end

-- 获取助威的所有方法
function oceanExpeditionVoApi:getCheerAllMethod(layerNum,parent)

	local retTb = {}

	-- 采集资源
	local methTb1 = {}
	methTb1.iconbg = "blueBg.png"
	methTb1.icon = "Icon_tie_kuang.png"
	methTb1.iconScale = 85/139
	methTb1.desc = getlocal("oceanExpedition_cheer_desc_1",{FormatNumber(oceanExpeditionCfg.morale.collect)})
	table.insert(retTb,methTb1)

	-- 造船
	local methTb2 = {}
	methTb2.iconbg = "blueBg.png"
	methTb2.icon = "Icon_tan_ke_gong_chang.png" 
	methTb2.iconScale = 85/330
	methTb2.desc = getlocal("oceanExpedition_cheer_desc_2",{oceanExpeditionCfg.morale.collect})
	local function hander()
		local tabStr={getlocal("oceanExpedition_cheer_ship_detail_1")}
        for k,v in pairs(oceanExpeditionCfg.morale.proShip) do
            local str = getlocal("oceanExpedition_cheer_ship_detail_2",{getlocal("serverCompetition_ship_color_"..G_shipColorMap[v[1]]),v[2]})
            table.insert(tabStr,str)
        end
        -- table.insert(tabStr,"\n")
        tabStr = G_reverseTable(tabStr)
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum,tabStr,25)
        sceneGame:addChild(dialog,layerNum)
	end
	methTb2.handler = hander
	methTb2.btnStr = getlocal("record_detail")
	table.insert(retTb,methTb2)

	-- 消耗体力
	local methTb3 = {}
	methTb3.icon = "energyIcon.png"
	methTb3.iconbg = "blueBg.png"
	methTb3.iconScale = 1.6
	methTb3.desc = getlocal("oceanExpedition_cheer_desc_3",{oceanExpeditionCfg.morale.costPower})
	table.insert(retTb,methTb3)

	-- 钻石献花
	local methTb4 = {}
	methTb4.icon = "oe_flower_icon.png"
	methTb4.iconbg = "blueBg.png"
	methTb4.desc = getlocal("oceanExpedition_cheer_desc_4",{oceanExpeditionCfg.morale.costFlowerMor,oceanExpeditionCfg.morale.costFlowerP})
	local function hander1()
		local cheerSt,cheerEt = self:getCheerTime()
		if base.serverTime<cheerSt or base.serverTime>cheerEt then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_cheer_prompt"),30)
			do return end
		end
		local costGems = oceanExpeditionCfg.morale.fowler2Money
		local function selectNumCallBack(selectNum)
			local function flowerCallBack()
				playerVoApi:setGems(playerVoApi:getGems()-selectNum*costGems)
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwar_betSuccessTip"),30)
				eventDispatcher:dispatchEvent("oe.morale.refresh")
			end
			self:requestCheerFlowers(flowerCallBack,selectNum,selectNum*costGems)
		end
		self:showSelectNumSmallDialog(layerNum,parent,100,selectNumCallBack,costGems,nil,playerVoApi:getGems())
	end
	methTb4.handler = hander1
	methTb4.btnStr = getlocal("serverwar_bet")
	table.insert(retTb,methTb4)

	-- 充值献花
	local methTb5 = {}
	methTb5.icon = "oe_flower_icon.png"
	methTb5.iconbg = "blueBg.png"
	methTb5.desc = getlocal("oceanExpedition_cheer_desc_5",{oceanExpeditionCfg.morale.recharge[1],oceanExpeditionCfg.morale.recharge[2]})
	local function hander2()
		local cheerSt,cheerEt = self:getCheerTime()
		if base.serverTime<cheerSt or base.serverTime>cheerEt then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_cheer_prompt2"),30)
			do return end
		end
		G_goToDialog("gb",layerNum)
	end
	methTb5.handler = hander2
	methTb5.btnStr = getlocal("ac_anniversary2_btn_gocharge")
	table.insert(retTb,methTb5)

	return retTb
end

-- 当前赛期状态，是否可以查看赛程
function oceanExpeditionVoApi:statusCanScheduler()
	if self:getStatus()<1 then
		return false 
	else
		return true
	end
end

-- 获取赛场id
function oceanExpeditionVoApi:getBid()
	return self.matchId
end

-- 获取是否已经设置部队 
function oceanExpeditionVoApi:checkHasSetTroops()
	local troops = tankVoApi:getTanksTbByType(self.troopType)
	local bRet = false
	for k,v in pairs(troops) do
		if v and v[2] and v[2]>0 then
			bRet = true
		end
	end
	return bRet
end

-- 是否有资格设置部队	
function oceanExpeditionVoApi:checkCanSetTroops(saveFlag)
	if self:getStatus()<1 then
		return 1
	end
	-- 已经确定名单,或者可以竞选元帅的
	if self.job>0 or (self.signUpStatus>0 and self.canMaster>0) then
	else
		return 2
	end
	if self:getStatus()==7 then
		local isFighting,leftTime = self:checkIsFighting()
		if isFighting==true then
			return 3
		else
			if leftTime<oceanExpeditionCfg.diffTime*60 then
				return 4,oceanExpeditionCfg.diffTime
			end
		end
	end
	if saveFlag==true and self:getStatus()>7 then
		return 5
	end
	if oceanExpeditionVoApi:checkMyServerOut()==true then
		return 6
	end
	return 0
end

-- 获取当前申请的队伍id
function oceanExpeditionVoApi:getApplyTeamId()
	return self.applyTeamId
end

-- 是否已经申请某个队伍
function oceanExpeditionVoApi:checkApplyByTeamId(tid)
	local applyTb = self:getApplyTeamId()
	if applyTb and applyTb[tid]==1 then
		return true
	else
		return false
	end
end

-- 本服队伍列表
function oceanExpeditionVoApi:getMyServerTeams()
	return self.teamList or {}
end

-- 获取本服某个队伍信息
function oceanExpeditionVoApi:getMyServerTeamInfo(tid)
	local bRet = {}
	if self.teamList and self.teamList[tid] and self.teamList[tid][4] then
		bRet = self.teamList[tid][4]
	end
	return bRet
end

-- 设置我的队伍旗帜
function oceanExpeditionVoApi:setMyTeamFlag(flag)
	if self.teamList and self.teamList[self.teamId] and self.teamList[self.teamId][4] then
		self.teamList[self.teamId][4].flag = flag
	end
end

-- 同意入队，加入成员数据
function oceanExpeditionVoApi:addMemberToMyTeam(memberVo)
	if self.teamList and self.teamList[self.teamId] and self.teamList[self.teamId][4] then
		if self.teamList[self.teamId][4].memberList and type(self.teamList[self.teamId][4].memberList)=="table" then
			table.insert(self.teamList[self.teamId][4].memberList,memberVo)
		end
	end
end

-- 更新某个队伍某个成员的部队信息
function oceanExpeditionVoApi:updateMemberTroopInfo(tid,uid,troop)
	if self.teamList and self.teamList[tid] and self.teamList[tid][4] then
		local memberList = self.teamList[tid][4].memberList
		if memberList and type(memberList)=="table" then
			for k,v in pairs(memberList) do
				if v[7]==uid then
					self.teamList[tid][4].memberList[k][8] = troop
				end
			end
		end
	end
end

-- 获取队员部队信息
function oceanExpeditionVoApi:getMemberTroopInfo(tid,uid)
	if self.teamList and self.teamList[tid] and self.teamList[tid][4] then
		local memberList = self.teamList[tid][4].memberList
		if memberList and type(memberList)=="table" then
			for k,v in pairs(memberList) do
				if v[7]==uid then
					return v[8]
				end
			end
		end
	end
end

-- 本地数据移除队员
function oceanExpeditionVoApi:removeTeamMemberByUid(tid,uid)
	if self.teamList and self.teamList[tid] and self.teamList[tid][4] then
		local memberList = self.teamList[tid][4].memberList
		if memberList and type(memberList)=="table" then
			local removeIdx = nil
			for k,v in pairs(memberList) do
				if v[7]==uid then
					removeIdx = k
				end
			end
			if removeIdx then
				table.remove(self.teamList[tid][4].memberList,removeIdx)
			end
		end
	end
end

-- 备战期是否可以查看战场
function oceanExpeditionVoApi:checkCanWatchBattleWait()
	if (self:getMyJob()==1 or self:getMyJob()==2) and self:getMyTeamId()<100 then
		return true
	else
		return false
	end
end

-- 战斗期是否可以进入战场
function oceanExpeditionVoApi:checkCanEnterBattleGround()
	if self:getMyJob()>0 and self:getMyTeamId()<100 then
		return true
	else
		return false
	end
end

-- 第idx天的战斗是否已经可以显示结果
function oceanExpeditionVoApi:checkCanDisplayResult(idx)
	local time = self.st + oceanExpeditionCfg.tpTime*86400 + (idx-1)*86400 + oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60
	if base.serverTime>time then
		return true
	else
		return false
	end
end

-- 获取旗帜精灵(带队伍编号)
function oceanExpeditionVoApi:getTeamFlagSp(teamId,flagTb,height)

	local teamFlagBg,teamFlagIcon = allianceFlagVoApi:getFlagOnWorldScene(flagTb[1],flagTb[2],flagTb[3],flagTb[4])
    teamFlagBg:setAnchorPoint(ccp(0.5,0.5))
    local flagScale = height/teamFlagBg:getContentSize().height
    teamFlagBg:setScale(flagScale)
    
    teamFlagIcon:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height/2)
    teamFlagBg:addChild(teamFlagIcon)

    local poleSp = CCSprite:createWithSpriteFrameName("alliancePole.png")
    poleSp:setAnchorPoint(ccp(0.5,1))
    poleSp:setPosition(teamFlagBg:getContentSize().width/2,teamFlagBg:getContentSize().height+12)
    teamFlagBg:addChild(poleSp,-1)

	local flagSp = CCSprite:createWithSpriteFrameName("oe_team_id_bg.png")
	flagSp:setAnchorPoint(ccp(1,0))
	flagSp:setPosition(teamFlagBg:getContentSize().width+25,30)
	flagSp:setScale(0.7/flagScale)
	teamFlagBg:addChild(flagSp)

	local teamIdLb = GetTTFLabelWrap(teamId,G_t5,CCSizeMake(flagSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	teamIdLb:setAnchorPoint(ccp(0.5,0.5))
	teamIdLb:setPosition(flagSp:getContentSize().width/2,flagSp:getContentSize().height/2+2)
	flagSp:addChild(teamIdLb)

    return teamFlagBg
end

function oceanExpeditionVoApi:getShopBuyNum(shopId,propKey)
	local bRet = 0
	if self.shopBuyNum and self.shopBuyNum[shopId] and self.shopBuyNum[shopId][propKey] then
		bRet = self.shopBuyNum[shopId][propKey]
	end
	return bRet
end

function oceanExpeditionVoApi:getFormationInfo(fid)
	local formationCfg = oceanExpeditionCfg.formation[fid]
	local formationInfo = {}
	formationInfo.name = getlocal("oceanExpedition_formation_name_"..fid)
	-- 克制的阵型
	local sonId = fid-1
	if sonId<1 then
		sonId = SizeOfTable(oceanExpeditionCfg.formation)
	end
	formationInfo.sonName = getlocal("oceanExpedition_formation_name_"..sonId)
	-- 被克制的阵型
	local dadId = fid+1
	if dadId>SizeOfTable(oceanExpeditionCfg.formation) then
		dadId = 1
	end
	formationInfo.dadName = getlocal("oceanExpedition_formation_name_"..dadId)
	formationInfo.buff = {}
	for k,v in pairs(formationCfg) do
		local effect = tenderVoApi:getBuffNameByAttKey(v.att)
		if v.value<0 then
			effect=effect..(v.value*100).."%%"
		else
			effect=effect.."+"..(v.value*100).."%%"
		end
		local str = getlocal("oceanExpedition_formation_buff_pos",{k,effect})
		table.insert(formationInfo.buff,str)
	end
	return formationInfo
end

function oceanExpeditionVoApi:getBattingData()
	return self.battlingData
end

-- 检测点击者的身份
function oceanExpeditionVoApi:checkClickerJob()
	if self:checkHasSetTroops()==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_sign_prompt_1"),28)
		return false
	end
	return true
end

function oceanExpeditionVoApi:getMyReportData()
	return self.myReportData
end

function oceanExpeditionVoApi:getBattleDayNum()
	return self.battleDayNum
end

-- 获取本服元帅信息
function oceanExpeditionVoApi:getMasterInfo()
	return self.masterInfo
end

-- 获取buff属性加成
function oceanExpeditionVoApi:getBuffEffect(masterType,teamId)
	if masterType==1 then
		return self.masterBuff
	else
		return self.teamBuff[teamId]
	end
end

-- 帮助文字
function oceanExpeditionVoApi:getHelpContentList(showType)
	local list = {}
	local colorList = {}
	local temNum = 20
	local headStr = "oceanExpedition_help"
	if showType==2 then
		headStr = "oceanExpedition_battle"
	end
	for titleIndex=1,temNum do
		local title=getlocal(headStr.."_title_"..titleIndex)
		if string.find(title,headStr)==nil then
			local tb = {}
			tb.title=title
			for subtitleIndex=1,temNum do
				local function addContent()
					local subtitle = getlocal(headStr.."_subtitle_"..titleIndex.."_"..subtitleIndex)
					if string.find(subtitle,headStr)==nil then
						tb["subtitle"..subtitleIndex]=subtitle
						-- print("---dmj-----su:".."subtitle"..subtitleIndex.."---titleIndex:"..titleIndex)
						for contentIndex=1,temNum do
							local content
							if showType==1 and titleIndex==1 and subtitleIndex==2 and contentIndex==1 then
								content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex,{oceanExpeditionCfg.marLimit})
							else
								content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex)
							end
							if string.find(content,headStr)==nil then
								-- print("---dmj-----su:".."titleIndex"..titleIndex.."---subtitleIndex:"..subtitleIndex.."---contentIndex"..contentIndex)
								tb["content"..subtitleIndex.."_"..contentIndex]=content
							end
						end
					end
				end
				addContent()
			end
			table.insert(list,tb)
		end
	end
	return list,colorList
end

-- 设置伟大领袖特权结束时间
function oceanExpeditionVoApi:setMasterLabelTime(time)
	self.masterLabelTime = time
	if self.masterLoginFlag==0 and self:getMasterSet(2)==true then
		self.masterLoginFlag = 1
	end
end

-- 检查伟大领袖特权有效
function oceanExpeditionVoApi:checkMasterLabelTime()
	local st = self.masterLabelTime - oceanExpeditionCfg.winnerBuffTime*60
	if base.serverTime>=st and base.serverTime<=self.masterLabelTime then
		return true
	else
		return false
	end
end

-- 初始化伟大领袖特权开关
function oceanExpeditionVoApi:initMasterSet()
	for k=1,3 do
		local key=base.curZoneID.."@"..playerVoApi:getUid().."@oeMasterSet"..k
        self.masterSet[tostring(k)]=CCUserDefault:sharedUserDefault():getStringForKey(key)
	end
end

-- 设置伟大领袖特权开关
function oceanExpeditionVoApi:setMasterSet(setIdx,flag)
	setIdx = tostring(setIdx)
	self.masterSet[setIdx] = tostring(flag)
	local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@oeMasterSet"..setIdx
    local valueStr=tostring(flag)
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

-- 获取伟大领袖特权开关
-- setIdx: 1=伟大领袖称号 2=上线全服公告 3=角色名 聊天字体 金色
function oceanExpeditionVoApi:getMasterSet(setIdx)
	if self:checkMasterLabelTime()==false then
		do return false end
	end
	if SizeOfTable(self.masterSet)<=0 then
		self:initMasterSet()
	end
	setIdx = tostring(setIdx)
	if self.masterSet[setIdx]=="0" then
		return false
	else
		return true
	end
end

-- 检查我的服务器是否已经被淘汰
function oceanExpeditionVoApi:checkMyServerOut()
	local bRet = false
	local maxTick = #self.scheduleList
	maxTick = math.min(maxTick,self.battleDayNum)
	for k=1,maxTick do
		local time2 = self.st + oceanExpeditionCfg.tpTime*86400 + (k-1)*86400 + oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60
		if base.serverTime<=time2 then
			if self.outTick<k then
				bRet = true
			end
		end
	end
	return bRet
end

function oceanExpeditionVoApi:tick()
	if base.chatLoginFlag==true and self.masterLoginFlag==1 then
		self.masterLoginFlag = 2
		chatVoApi:oceanExpeditionMasterLogin()
	end
end
