allianceVoApi={
	allianceReqAndRankList={},	--无军团时，可加入军团
	allianceRankList={},		--有军团时，排行榜
	allianceGoodList={},		--无军团时，排行榜，包括已经申请饿军团
	allianceSearchList={},
	allianceDomainList={},--军团领地排行榜
	selfAlliance=nil,
	perPageNum=20,
	listMaxNum=100,
	reqAndRankListMaxNum=100,
	goodListMaxNum=50,
	page=1,
	searchPage=1,
	domainPage = 1,--军团领地排行界面当前显示页数
	requestsList={},			--无军团时，申请列表
    lastGetListTime=0,
    lastGetDomainListTime=0,--上一次拉军团领地排行榜的时间（用来刷新数据10分钟1次）
    sendEmailMaxNum=20,
    sendEmailNum=0,
    donateMaxNum=6,
    allianceMaxLevel=30,		--军团的最大等级，从后台传过来，如果后台没传的话默认是30，后面有get和set方法
    showListType=1,
    needFlag={0,0},
    
    lastActiveSt=0,

    unReadEventNum=0, --未读取的军团事件数量

    recommendList=nil,--推荐的可加入军团
    recommendListLastTs = 0,--推荐的可加入军团上次从后端拉取时间戳，防止频繁拉取信息
    joinAid = nil,--已加入的军团，等待后端确定("alliance.join"返回，正在等待"alliance.get"请求的返回值)

    recruitmentNum=nil,--世界发送招贤纳士公告次数
    recruitmentLastTs=nil,--上次发送招贤纳士公告时间戳
    recruitmentLastTs2=nil,--前端用
    -- recruitmentList=nil,--单独从后端请求的军团
	recommonflag = false, --可以请求推荐军团标记
	recommonTimes = 0,--军团推荐拒绝时间间隔
	lasttime = 0, -- 上一次推荐时间
	isOpen = false, -- 是否开启了面板

    require "luascript/script/game/gamemodel/alliance/allianceVo",
}
function allianceVoApi:clear()
	self:clearReqAndRankList()
	self:clearRankList()
	self:clearGoodList()
	self:clearSearchList()
	self.selfAlliance=nil
	self:clearRequestsList()
    self.lastGetListTime=0
    self.page=1
	self.searchPage=1
	self.sendEmailNum=0
	self.showListType=nil
	self.needFlag=nil
	allianceSkillVoApi:clear()
    allianceEventVoApi:clear()
    allianceFubenVoApi:clear()
    
    self.lastActiveSt=0

    self.unReadEventNum=0
    self:clearRecommendList()
    self.recommendListLastTs = 0
    self.recruitmentNum = nil
    self.recruitmentLastTs = nil
    self.recruitmentLastTs2 = nil
    -- self.recruitmentList = nil
    self.joinAid = nil
    self.lastGetDomainListTime = 0
    self.allianceDomainList = {}
	self.recommonflag = false
	self.recommonTimes = nil 
	self.lasttime = nil
	self.isOpen = false 
end
function allianceVoApi:clearReqAndRankList()
	for k,v in pairs(self.allianceReqAndRankList) do
		self.allianceReqAndRankList[k]=nil
	end
	self.allianceReqAndRankList={}
end
function allianceVoApi:clearRequestsList()
	for k,v in pairs(self.requestsList) do
		self.requestsList[k]=nil
	end
	self.requestsList={}
end
function allianceVoApi:clearSelfAlliance()
	self.selfAlliance=nil
	self.joinAid = nil
end
function allianceVoApi:clearRankList()
	for k,v in pairs(self.allianceRankList) do
		self.allianceRankList[k]=nil
	end
	self.allianceRankList={}
end
function allianceVoApi:clearGoodList()
	for k,v in pairs(self.allianceGoodList) do
		self.allianceGoodList[k]=nil
	end
	self.allianceGoodList={}
end
function allianceVoApi:clearSearchList()
	for k,v in pairs(self.allianceSearchList) do
		self.allianceSearchList[k]=nil
	end
	self.allianceSearchList={}
	self.searchPage=1
end
--[[
function allianceVoApi:formatSelfAllianceData(data,dataUser)
    self.selfAlliance=nil;
    self.selfAlliance=allianceVo:new()
    self.selfAlliance:initWithData(tonumber(data.aid),data.name,tonumber(data.exp),tonumber(data.level),tonumber(data.num),tonumber(data.maxnum),tonumber(data.rank),tonumber(data.fight),data.desc,tonumber(data.type),data.commander,data.notice,tonumber(data.oid),data.oname,nil,tonumber(data.commander_id),tonumber(data.fight_limit),tonumber(data.level_limit),tonumber(dataUser.role),data.alliancewar)

    print("公会data.aid=",data.aid,"data.name=",data.name,"data.exp=",data.exp,"data.level=",data.level,"data.num=",data.num,"data.maxnum=",data.maxnum,"data.rank=",data.rank,"data.fight=",data.fight,"data.desc=",data.desc,"data.type=",data.type,"data.commander=",data.commander,"data.notice=",data.notice,"data.oid=",data.oid,"data.oname=",data.oname,"data.commander_id=",data.commander_id,"data.fight_limit=",data.fight_limit,"data.level_limit=",data.level_limit,"dataUser.role=",dataUser.role)

end
]]

function allianceVoApi:formatSelfAllianceData(data)
    if self.selfAlliance==nil then
        self.selfAlliance=allianceVo:new()
    end
    if data.aid~=nil then
        self.selfAlliance.aid=tonumber(data.aid)
        self.joinAid = nil
    end
    if data.name~=nil then
        self.selfAlliance.name=data.name
    end
    if data.level_point~=nil then
        self.selfAlliance.exp=tonumber(data.level_point)
    end
    if data.level~=nil then
        self.selfAlliance.level=tonumber(data.level)
    end
    if data.num~=nil then
        self.selfAlliance.num=tonumber(data.num)
    end
    if data.maxnum~=nil then
        self.selfAlliance.maxnum=tonumber(data.maxnum)
    end
    if data.rank~=nil then
        self.selfAlliance.rank=tonumber(data.rank)
    end
    if data.fight~=nil then
        self.selfAlliance.fight=tonumber(data.fight)
    end
    if data.desc~=nil then
        self.selfAlliance.desc=data.desc
    end
    if data.type~=nil then
        self.selfAlliance.type=tonumber(data.type)
    end
    if data.commander~=nil then
        self.selfAlliance.leaderName=data.commander
    end
    if data.notice~=nil then
        self.selfAlliance.notice=data.notice
    end
    if data.oid~=nil then
        self.selfAlliance.oid=tonumber(data.oid)
    end
    if data.oname~=nil then
        self.selfAlliance.oname=data.oname
    end
    if data.commander_id~=nil then
        self.selfAlliance.leaderId=data.commander_id
    end
    if data.fight_limit~=nil then
        self.selfAlliance.fight_limit=tonumber(data.fight_limit)
    end
    if data.level_limit~=nil then
        self.selfAlliance.level_limit=tonumber(data.level_limit)
    end
    if data.groupmsg_limit~=nil then
    	self.selfAlliance.groupmsg_limit=tonumber(data.groupmsg_limit)
    end
    if data.groupmsg_ts~=nil then
        self.selfAlliance.groupmsg_ts=tonumber(data.groupmsg_ts)
    end
    if data.point~=nil then
        self.selfAlliance.point=tonumber(data.point)
    end
    
    if data.ainfo ~= nil then
        self.selfAlliance.ainfo=data.ainfo
        if data.ainfo.a ~= nil then
            self.selfAlliance.ainfo.a=data.ainfo.a
        end
        if data.ainfo.r ~= nil then
            self.selfAlliance.ainfo.r=data.ainfo.r
        end
    end
    
    if data.apoint ~= nil then  --军团活跃度
        self.selfAlliance.apoint=tonumber(data.apoint)
    end
    
    if data.setname_at~=nil then
        self.selfAlliance.setname_at=tonumber(data.setname_at)
    end

    if data.apoint_at ~= nil then  --刷新军团活跃度的时间戳
        self.selfAlliance.apoint_at=tonumber(data.apoint_at)
    end
    if self.selfAlliance.apoint_at==nil then
        self.selfAlliance.apoint_at=0
    end
    if data.alevel ~= nil then  --军团活跃度
        self.selfAlliance.alevel=tonumber(data.alevel)
    end
    
    if data.apoint_at and G_isToday(data.apoint_at)==false and self.selfAlliance.ainfo then
       self.selfAlliance.ainfo={}
    end

    -- 军团旗帜
    if data.logo then
    	self.selfAlliance.allianceFlag = data.logo
    end

    if data.territorylv then
    	self.territorylv = tonumber(data.territorylv)
    end
end
function allianceVoApi:formatAllianceWrData(data)
    if self.selfAlliance~=nil and data~=nil then
        self.selfAlliance.alliancewar=data
    end
end
function allianceVoApi:setAllianceDonateMembers(data)
    if self.selfAlliance~=nil and data~=nil then
        self.selfAlliance.allianceDonateMembers=data
    end

end

function allianceVoApi:setAllianceAddDonateCount(data)
    if self.selfAlliance~=nil and data~=nil then
        self.selfAlliance.addDonateCount=data
    end
end




function allianceVoApi:setRole(dataUser)
    if self.selfAlliance==nil then
        self.selfAlliance=allianceVo:new()
    end
    if dataUser~=nil then
	    if dataUser.role~=nil then
	        self.selfAlliance.role=tonumber(dataUser.role)
	    end
	    if dataUser.todayraisingcount~=nil then
	    	local donateCount={}
	    	donateCount.gold=dataUser.todayraisingcount.gold or 0
	    	donateCount.r1=dataUser.todayraisingcount.r1 or 0
	    	donateCount.r2=dataUser.todayraisingcount.r2 or 0
	    	donateCount.r3=dataUser.todayraisingcount.r3 or 0
	    	donateCount.r4=dataUser.todayraisingcount.r4 or 0
	        self.selfAlliance.donateCount=donateCount
	    end
	    if dataUser.raising_at~=nil then
	        self.selfAlliance.lastDonateTime=tonumber(dataUser.raising_at) or 0
	    end
	    if dataUser.join_at~=nil then
	        self.selfAlliance.joinTime=tonumber(dataUser.join_at) or 0
	    end
        if dataUser.ar~=nil then
            self.selfAlliance.ar = dataUser.ar
        end
        if dataUser.ar_at~=nil then
            self.selfAlliance.ar_at = dataUser.ar_at
        end

        if dataUser.territorylv then
        	self.selfAlliance.territorylv = data.territorylv
        end
	end
end

function allianceVoApi:getActiveReward()
    if self.selfAlliance then
        if self.selfAlliance.ar and self.selfAlliance.ar_at and G_isToday(self.selfAlliance.ar_at) and self.selfAlliance.ar.a then
            return self.selfAlliance.ar.a
        else
            return {}
        end
    end
end

function allianceVoApi:getActiveRewardTotal()
    if self.selfAlliance then
        if self.selfAlliance.ar and self.selfAlliance.ar_at and G_isToday(self.selfAlliance.ar_at) and self.selfAlliance.ar.r then
            return self.selfAlliance.ar.r
        else
            return {}
        end
    end
end
function allianceVoApi:refreshActiveReward(reward,rewardTime)
    if self.selfAlliance then
        self.selfAlliance.ar =reward
        self.selfAlliance.ar_at=rewardTime
    end
end
function allianceVoApi:formatData(data)
	if data then
		if self:isHasAlliance() then
			if data.ranklist and SizeOfTable(data.ranklist)>0 then
				self:clearRankList()
				local ranklistNum=0
				for k,v in pairs(data.ranklist) do
					local avo = allianceVo:new()
					local requests--=tonumber(v.rank)
					-- if v.requests and type(v.requests)=="table" then
					-- 	requests=v.requests
					-- end
					local fight_limit=0
					local level_limit=0
					local territorylv = 0--军团领地主基地等级
					if v.fight_limit then
						fight_limit=tonumber(v.fight_limit)
					end
					if v.level_limit then
						level_limit=tonumber(v.level_limit)
					end
					if v.territorylv then
						territorylv = tonumber(v.territorylv)
					end
					if ranklistNum<self:getListMaxNum() then
					    avo:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
						avo:initWithData2(territorylv)
						table.insert(self.allianceRankList,avo)
						ranklistNum=ranklistNum+1
					end
				end
				local function sortRankAsc(a, b)
	            	return a.rank < b.rank
		        end
		        table.sort(self.allianceRankList,sortRankAsc)
		        self:setPage(1)
		        
		    end
		else
			-- if (data.ranklist and SizeOfTable(data.ranklist)>0) or (data.mylist and SizeOfTable(data.mylist)>0) then
			if (data.ranklist and SizeOfTable(data.ranklist)>0) then
				self:clearReqAndRankList()
	            self:clearRequestsList()
	            local listNum=0
				if data.mylist and SizeOfTable(data.mylist)>0 then
					local function sortRankAsc111(a, b)
						if a.rank and b.rank then
		            		return a.rank < b.rank
		            	end
			        end
		        	table.sort(data.mylist,sortRankAsc111)
					for k,v in pairs(data.mylist) do
						local avo3 = allianceVo:new()
						local requests--=tonumber(v.rank)
						-- if v.requests and type(v.requests)=="table" then
						-- 	requests=v.requests
						-- end
						local fight_limit=0
						local level_limit=0
						local territorylv = 0--军团领地主基地等级
						if v.fight_limit then
							fight_limit=tonumber(v.fight_limit)
						end
						if v.level_limit then
							level_limit=tonumber(v.level_limit)
						end
						if v.territorylv then
							territorylv = tonumber(v.territorylv)
						end
					    avo3:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
						avo3:initWithData2(territorylv)
						table.insert(self.allianceReqAndRankList,avo3)
	                    table.insert(self.requestsList,tonumber(v.aid))
	                    listNum=listNum+1
					end
					self.showListType=1
				end
				if data.ranklist and SizeOfTable(data.ranklist)>0 then
					local function sortRankAsc1(a, b)
						if a.rank and b.rank then
		            		return a.rank < b.rank
		            	end
			        end
		        	table.sort(data.ranklist,sortRankAsc1)
					for k,v in pairs(data.ranklist) do
						local avo1 = allianceVo:new()
						local requests--=tonumber(v.rank)
						-- if v.requests and type(v.requests)=="table" then
						-- 	requests=v.requests
						-- end
						local fight_limit=0
						local level_limit=0
						local territorylv = 0--军团领地主基地等级
						if v.fight_limit then
							fight_limit=tonumber(v.fight_limit)
						end
						if v.level_limit then
							level_limit=tonumber(v.level_limit)
						end
						if v.territorylv then
							territorylv = tonumber(v.territorylv)
						end
						local isExist=false
						if data.mylist and SizeOfTable(data.mylist)>0 then
							for m,n in pairs(data.mylist) do
								if tostring(v.aid)==tostring(n.aid) then
									isExist=true
								end
							end
						end
						if isExist==false and listNum<self:getReqAndRankListMaxNum() then
						    avo1:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
							avo1:initWithData2(territorylv)
							table.insert(self.allianceReqAndRankList,avo1)
							listNum=listNum+1
						end
					end
					self.showListType=1
				end
		        self:setPage(1)
		        
		    end
		end
	    -- if (data.list and SizeOfTable(data.list)>0) or (data.mylist and SizeOfTable(data.mylist)>0) then
	    if (data.list and SizeOfTable(data.list)>0) then
			self:clearGoodList()
            self:clearRequestsList()
            local listNum=0
			if data.mylist and SizeOfTable(data.mylist)>0 then
				local function sortRankAsc11(a, b)
					if a.rank and b.rank then
	            		return a.rank < b.rank
	            	end
		        end
	        	table.sort(data.mylist,sortRankAsc11)
				for k,v in pairs(data.mylist) do
					local avo3 = allianceVo:new()
					local requests=tonumber(v.rank)
					-- if v.requests and type(v.requests)=="table" then
					-- 	requests=v.requests
					-- end
					local fight_limit=0
					local level_limit=0
					local territorylv = 0
					if v.fight_limit then
						fight_limit=tonumber(v.fight_limit)
					end
					if v.level_limit then
						level_limit=tonumber(v.level_limit)
					end
					if v.territorylv then
						territorylv = tonumber(v.territorylv)
					end
				    avo3:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
					avo3:initWithData2(territorylv)
					table.insert(self.allianceGoodList,avo3)
                    table.insert(self.requestsList,tonumber(v.aid))
                    listNum=listNum+1
				end
				self.showListType=0
			end
			if data.list and SizeOfTable(data.list)>0 then
				local function sortRankAsc1(a, b)
					if a.rank and b.rank then
	            		return a.rank < b.rank
	            	end
		        end
	        	table.sort(data.list,sortRankAsc1)
				for k,v in pairs(data.list) do
					local avo1 = allianceVo:new()
					local requests--=tonumber(v.rank)
					-- if v.requests and type(v.requests)=="table" then
					-- 	requests=v.requests
					-- end
					local fight_limit=0
					local level_limit=0
					local territorylv = 0
					if v.fight_limit then
						fight_limit=tonumber(v.fight_limit)
					end
					if v.level_limit then
						level_limit=tonumber(v.level_limit)
					end
					if v.territorylv then
						territorylv = tonumber(v.territorylv)
					end
					local isExist=false
					if data.mylist and SizeOfTable(data.mylist)>0 then
						for m,n in pairs(data.mylist) do
							if tostring(v.aid)==tostring(n.aid) then
								isExist=true
							end
						end
					end
					if isExist==false and listNum<self:getGoodListMaxNum() then
					    avo1:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
						avo1:initWithData2(territorylv)
						table.insert(self.allianceGoodList,avo1)
						listNum=listNum+1
					end

				end
				self.showListType=0
			end
			-- local function sortRankAsc1(a, b)
			-- 	if a.requests and b.requests and a.requests==b.requests then
			-- 		return a.requests < b.requests
			-- 	else
   --          		return a.rank < b.rank
   --          	end
	  --       end
	  --       table.sort(self.allianceGoodList,sortRankAsc1)
	        self:setPage(1)
		end
		if data.searchlist and SizeOfTable(data.searchlist)>0 then
			self:clearSearchList()
			for k,v in pairs(data.searchlist) do
				local avo2 = allianceVo:new()
				local requests--=tonumber(v.rank)
				-- if v.requests and type(v.requests)=="table" then
				-- 	requests=v.requests
				-- end
				local fight_limit=0
				local level_limit=0
				local territorylv = 0
				if v.fight_limit then
					fight_limit=tonumber(v.fight_limit)
				end
				if v.level_limit then
					level_limit=tonumber(v.level_limit)
				end
				if v.territorylv then
					territorylv = tonumber(v.territorylv)
				end
			    avo2:initWithData(tonumber(v.aid),v.name,tonumber(v.exp),tonumber(v.level),tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),v.desc,tonumber(v.type),v.commander,v.notice,tonumber(v.oid),v.oname,requests,tonumber(v.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
				avo2:initWithData2(territorylv)
				table.insert(self.allianceSearchList,avo2)
			end
			local function sortRankAsc2(a, b)
            	return a.rank < b.rank
	        end
	        table.sort(self.allianceSearchList,sortRankAsc2)
	        self:setSearchPage(1)
		end
	end
end
--[[
function allianceVoApi:updateRequestsList(data)
	if data and type(data)=="table" then
		self.requestsList=data
	end
end
]]

function allianceVoApi:getNeedFlag(showType)
	if self.needFlag==nil or SizeOfTable(self.needFlag)==0 then
		self.needFlag={0,0}
	end
	if showType then
		return self.needFlag[showType+1]
	end
	return 0
end
function allianceVoApi:setNeedFlag(showType,needFlag)
	if self.needFlag==nil or SizeOfTable(self.needFlag)==0 then
		self.needFlag={0,0}
	end
	if showType then
		self.needFlag[showType+1]=needFlag
	else
		self.needFlag={needFlag,needFlag}
	end
end
function allianceVoApi:getNeedGetList()
    local needFlag=false
    if base.serverTime-self.lastGetListTime>(60*10) then
        needFlag=true
    end
    return needFlag
end
function allianceVoApi:getLastListTime()
    return self.lastGetListTime
end
function allianceVoApi:setLastListTime(time)
    if time then
        self.lastGetListTime=time
    end
end

function allianceVoApi:getShowListType()
	return self.showListType
end
function allianceVoApi:setShowListType(showListType)
	self.showListType=showListType
end
function allianceVoApi:getPerPageNum()
	return self.perPageNum
end
function allianceVoApi:getListMaxNum()
	return self.listMaxNum
end
function allianceVoApi:getGoodListMaxNum()
	return self.goodListMaxNum
end
function allianceVoApi:getReqAndRankListMaxNum()
	return self.reqAndRankListMaxNum
end
function allianceVoApi:getPage()
	return self.page
end

function allianceVoApi:setSearchPage(page)
	if page then
		self.searchPage=page
	else
		self.searchPage=self.searchPage+1
	end
end
function allianceVoApi:setPage(page)
	if page then
		self.page=page
	else
		self.page=self.page+1
	end
end
function allianceVoApi:hasMore(showType)
	if showType==nil then
		showType=0
	end
	if showType==0 then		--排名和推荐列表
		local num=self:getRankOrGoodNum()
		--if num>(self.page*self.perPageNum) and num<self.listMaxNum then
		if num>(self.page*self.perPageNum) then
			return true
		end
		return false
	elseif showType==1 then	--搜索列表
		local num=self:getSearchNum()
		--if num>(self.searchPage*self.perPageNum) and num<self.listMaxNum then
		if num>(self.searchPage*self.perPageNum) then
			return true
		end
		return false
	elseif showType==2 then--军团领地
		local num = self:getDomainNum()
		if num >(self.domainPage*self.perPageNum) then
			return true
		end
		return false
	end
end
function allianceVoApi:getShowList()
	local showList={}
	if self:hasMore(0) then
        local list=self:getRankOrGoodList()
		for k,v in pairs(list) do
			if k>(self.page*self.perPageNum) and k<=((self.page+1)*self.perPageNum) then
				table.insert(showList,{index=k,alliance=v})
			end
		end
		self:setPage()
	end
	return showList
end
function allianceVoApi:getShowSearchList()
	local showList={}
	if self:hasMore(1) then
		local list=allianceVoApi:getSearchList()
		for k,v in pairs(list) do
			if k>(self.searchPage*self.perPageNum) and k<=((self.searchPage+1)*self.perPageNum) then
				table.insert(showList,{index=k,alliance=v})
			end
		end
		self:setSearchPage()
	end
	return showList
end
function allianceVoApi:getShowNum()
	local listNum=self:getRankOrGoodNum()
	local showNum=listNum
	if listNum>(self.page*self.perPageNum) then
		showNum=(self.page*self.perPageNum)
	end
	return showNum
end
function allianceVoApi:getShowSearchNum()
	local searchlistNum=self:getSearchNum()
	local showNum=searchlistNum
	if searchlistNum>(self.searchPage*self.perPageNum) then
		showNum=(self.searchPage*self.perPageNum)
	end
	return showNum
end
--退出和加入军团时，清空排行和推荐列表，再打开面板重新拉数据
function allianceVoApi:clearRankAndGoodList()
	self:clearRankList()
	self:clearGoodList()
	self:clearReqAndRankList()
	if allianceDomainVoApi then
		allianceDomainVoApi:clear()
	end
end
function allianceVoApi:getRankOrGoodNum()
	local list=self:getRankOrGoodList()
	if list then
		return SizeOfTable(list)
	end
	return 0
	--return SizeOfTable(self.allianceRankList)
end
--有军团返回排名，无军团返回推荐
function allianceVoApi:getRankOrGoodList()
	if self:isHasAlliance() then
		return self.allianceRankList
	else
		if self.showListType==0 then
			return self.allianceGoodList
		else
			return self.allianceReqAndRankList
		end
		
	end
end
function allianceVoApi:getReqAndRankNum()
	return SizeOfTable(self.allianceReqAndRankList)
end
function allianceVoApi:getReqAndRankList()
	return self.allianceReqAndRankList
end
function allianceVoApi:getRankNum()
	return SizeOfTable(self.allianceRankList)
end
function allianceVoApi:getRankList()
	return self.allianceRankList
end
function allianceVoApi:getGoodNum()
	return SizeOfTable(self.allianceGoodList)
end
function allianceVoApi:getGoodList()
	return self.allianceGoodList
end
function allianceVoApi:getSearchNum()
	return SizeOfTable(self.allianceSearchList)
end
function allianceVoApi:getSearchList()
	return self.allianceSearchList
end

function allianceVoApi:getRequestsNum()
	return SizeOfTable(self.requestsList)
end
function allianceVoApi:getRequestsList()
	return self.requestsList
end
--获取列表中自己军团信息
function allianceVoApi:getSelfAllianceByList()
	local selfAlliance=self:getSelfAlliance()
	if selfAlliance then
		local list=self:getRankList()
		if list then
			for k,v in pairs(list) do
				if tostring(v.aid)==tostring(selfAlliance.aid) then
					do return v end
				end
			end
		end
		return selfAlliance
	end
end
--自己军团信息
function allianceVoApi:getSelfAlliance()
	-- return self.selfAlliance
	-- local aid=playerVoApi:getPlayerAid()
	if self.selfAlliance~=nil then
		return self.selfAlliance
	else
		return nil
	end
end

function allianceVoApi:getListMaxNum()
	return self.listMaxNum
end

--判断是否加入军团
function allianceVoApi:isHasAlliance()
	local aid=playerVoApi:getPlayerAid()
	local selfAlliance=self:getSelfAlliance()
    if selfAlliance~=nil then
	--if aid and tonumber(aid)>0 then
		return true
	else
		return false
	end
end
--判断是否在同一个军团
function allianceVoApi:isSameAlliance(allianceName)
	local selfAlliance=self:getSelfAlliance()
	if self:isHasAlliance() and allianceName and tostring(selfAlliance.name)==tostring(allianceName) then
		return true
	end
	return false
end
--[[
function allianceVoApi:getAllianceFromList(type,aid)
	if aid then
		local allianceList={}
		if type==1 then
			allianceList=allianceVoApi:getRankList()
		elseif type==2 then
			allianceList=allianceVoApi:getGoodList()
		elseif type==3 then
			allianceList=allianceVoApi:getSearchList()
		end

		for k,v in pairs(allianceList) do
			if v and tostring(v.aid)==tostring(aid) then
				return v
			end
		end
	end
	return nil
end
]]
--是否已经申请过的军团checkMyAlliance  是否检查当前是否有军团 默认检查
function allianceVoApi:isHasApplyAlliance(alliance,checkMyAlliance)
    if checkMyAlliance ~= false and self:isHasAlliance() then
        do return false end
    end
	local requestsList=allianceVoApi:getRequestsList()
	if requestsList and SizeOfTable(requestsList)>0 then
        for k,v in pairs(requestsList) do
            if tostring(v)==tostring(alliance.aid) then
                return true
            end
        end
    end
	return false
end

--是否符合申请加入条件
function allianceVoApi:isCanApply(alliance)
	if alliance then
		if self:isCanApplyByFightLimit(alliance.fight_limit) and self:isCanApplyByLevelLimit(alliance.level_limit) then
			if alliance.num<alliance.maxnum then
				return true
			end
		end
	end
	return false
end
--是否符合申请加入的战力条件
function allianceVoApi:isCanApplyByFightLimit(fight_limit)
	if fight_limit and tonumber(fight_limit) then
		local selfPower=playerVoApi:getPlayerPower()
		if selfPower<tonumber(fight_limit) then
			return false
		end
	end
	return true
end
--是否符合申请加入的等级条件
function allianceVoApi:isCanApplyByLevelLimit(level_limit)
	if level_limit and tonumber(level_limit) then
		local selfLevel=playerVoApi:getPlayerLevel()
		if selfLevel<tonumber(level_limit) then
			return false
		end
	end
	return true
end


function allianceVoApi:requestsIsFull()
	if self.requestsList then
		if SizeOfTable(self.requestsList)>=5 then
			return true
		end
	end
	return false
end
--申请加入需要审批的军团，修改军团列表数据
function allianceVoApi:addApply(aid)
	--[[
	if self.allianceGoodList then
		for k,v in pairs(self.allianceGoodList) do
			if v and tostring(v.aid)==tostring(aid) then
				if self.allianceGoodList[k].requests==nil then
					self.allianceGoodList[k].requests={}
				end
				table.insert(self.allianceGoodList[k].requests,playerVoApi:getUid())
			end
		end
	end
	]]
	if aid then
		for k,v in pairs(self.requestsList) do
			if v and tostring(v)==tostring(aid) then
				do return end
			end
		end
		table.insert(self.requestsList,aid)
	end
end
--取消申请加入军团，修改军团列表数据
function allianceVoApi:removeApply(aid)
	--[[
	if self.allianceGoodList then
		for k,v in pairs(self.allianceGoodList) do
			if v and tostring(v.aid)==tostring(aid) and self.allianceGoodList[k].requests then
				for m,n in pairs(self.allianceGoodList[k].requests) do
					if tostring(n)==tostring(playerVoApi:getUid()) then
						self.allianceGoodList[k].requests[m]=nil
					end
				end
			end
		end
	end
	]]
	if aid then
		if self.requestsList and SizeOfTable(self.requestsList) then
			for k,v in pairs(self.requestsList) do
				if v and tostring(v)==tostring(aid) then
					self.requestsList[k]=nil
					do return end
				end
			end
		end
	else
		if self.requestsList==nil then
			self.requestsList={}
		end
	end
end
--修改自己的军团数据，和列表中自己的军团数据
function allianceVoApi:setSelfAlliance(valueTab)
	if self.selfAlliance and valueTab and self.selfAlliance.aid==valueTab.aid then
		for k,v in pairs(valueTab) do
			self.selfAlliance[k]=v
		end
	end
    if self.allianceRankList and SizeOfTable(self.allianceRankList)>0 then
    	for m,n in pairs(self.allianceRankList) do
    		if valueTab and valueTab.aid and n and tostring(n.aid)==tostring(valueTab.aid) then
    			for i,j in pairs(valueTab) do
					self.allianceRankList[m][i]=j
				end
    		end
		end
    end
end
--根据军团id修改军团列表数据
function allianceVoApi:setAllianceByAid(allianceInfo)
    if allianceInfo and SizeOfTable(allianceInfo)>0 then
    	for k,v in pairs(self.allianceRankList) do 
    		if tostring(v.aid)==tostring(allianceInfo.aid) then
    			for m,n in pairs(v) do
    				if allianceInfo[m] then
    					if self.allianceRankList[k] then
    						self.allianceRankList[k][m]=allianceInfo[m]
    					end
    				end
    			end
    		end
    	end
    	for k,v in pairs(self.allianceGoodList) do 
    		if v.aid==allianceInfo.aid then
    			for m,n in pairs(v) do
    				if allianceInfo[m] then
    					if self.allianceGoodList[k] then
    						self.allianceGoodList[k][m]=allianceInfo[m]
    					end
    				end
    			end
    		end
    	end
    	for k,v in pairs(self.allianceSearchList) do 
    		if v.aid==allianceInfo.aid then
    			for m,n in pairs(v) do
    				if allianceInfo[m] then
    					if self.allianceSearchList[k] then
    						self.allianceSearchList[k][m]=allianceInfo[m]
    					end
    				end
    			end
    		end
    	end
    	if self.recommendList then
    		for k,v in pairs(self.recommendList) do
    			if v.aid==allianceInfo.aid then
	    			for m,n in pairs(v) do
	    				if allianceInfo[m] then
	    					if self.recommendList[k] then
	    						self.recommendList[k][m]=allianceInfo[m]
	    					end
	    				end
	    			end
	    		end
    		end
    	end
    end
end

function allianceVoApi:getSendEmailMaxNum()
	return self.sendEmailMaxNum
end
function allianceVoApi:getSendEmailNum()
	if self:isHasAlliance() then
		if G_isToday(self.selfAlliance.groupmsg_ts)==false then
			do return 0 end
		elseif self.selfAlliance.groupmsg_limit>self.sendEmailMaxNum then
			do return self.sendEmailMaxNum end
		end
		do return self.sendEmailNum end
	end
	do return 0 end
end
function allianceVoApi:setSendEmailNum(num)
	if self:isHasAlliance() then
        if G_isToday(self.selfAlliance.groupmsg_ts)==false then
            self.selfAlliance.groupmsg_limit=0
        end
		self.selfAlliance.groupmsg_ts=base.serverTime
        --print("num",num)
        --print("self.selfAlliance.groupmsg_limit",self.selfAlliance.groupmsg_limit)
		if num then
			self.selfAlliance.groupmsg_limit=num
		else--if self.selfAlliance.groupmsg_limit+1<=self.sendEmailMaxNum then
			self.selfAlliance.groupmsg_limit=self.selfAlliance.groupmsg_limit+1
		end
	end
end

--是否能发送军团邮件
function allianceVoApi:canSendAllianceEmail()
	if self:isHasAlliance() then
		local selfAlliance=self:getSelfAlliance()
        --print("G_isToday(selfAlliance.groupmsg_ts)",G_isToday(selfAlliance.groupmsg_ts))
		--print("selfAlliance.groupmsg_limit",selfAlliance.groupmsg_limit)
        --if selfAlliance and tostring(selfAlliance.role)=="2" and (G_isToday(selfAlliance.groupmsg_ts)==false or (G_isToday(selfAlliance.groupmsg_ts) and selfAlliance.groupmsg_limit<self.sendEmailMaxNum)) then
        if selfAlliance and (tonumber(selfAlliance.role)==1 or tonumber(selfAlliance.role)==2) and allianceVoApi:getSendEmailNum()<self.sendEmailMaxNum then
			return true
		end
	end
	return false
end

function allianceVoApi:getCanDonateIdxTb()
	local idxTb = {}
	-- -- 军团等级
	local aLv = allianceVoApi:getSelfAlliance().level
	-- if allianceVoApi:getSelfAlliance().level>=allianceVoApi:getMaxLevel() then
	-- else
	-- 	table.insert(idxTb, 0)
	-- end

	-- 军团科技
	for idx, v in pairs(allianceSkillCfg) do
		-- local skillLv=allianceSkillVoApi:getAllSkills()[idx].level
		-- if skillLv>=allianceVoApi:getMaxLevel() then -- 最大等级
		-- elseif tonumber(allianceSkillCfg[idx].allianceUnlockLevel)>aLv then -- 军团没到解锁等级
		-- elseif allianceSkillVoApi:getAllSkills()[idx] and allianceSkillVoApi:getAllSkills()[idx].level and allianceSkillVoApi:getAllSkills()[idx].level>=allianceVoApi:getMaxLevel() then -- 达到军团最大等级
		-- else
		-- 	table.insert(idxTb, idx)
		-- end
		table.insert(idxTb, idx)
	end
	return idxTb
end

function allianceVoApi:getAllianceDonateRequire(sid)
    local donateRequireTb1={}
    local donateRequireTb2={}
    local donateRequireTb3={}
    local goldRes=self:getDonateCount("gold")
    local r1Res=self:getDonateCount("r1")
    local r2Res=self:getDonateCount("r2")
    local r3Res=self:getDonateCount("r3")
    local r4Res=self:getDonateCount("r4")
    local timesTb={goldRes,r1Res,r2Res,r3Res,r4Res}
    for k,v in pairs(timesTb) do
        --取出当前技能捐献第几次
        --取出下次捐献需要的资源
        local nextCount=v+1
        if nextCount>self:getDonateMaxNum() then
        	nextCount=self:getDonateMaxNum()
        end
        donateRequireTb1[k]=playerCfg["allianceDonateResources"][nextCount]
        donateRequireTb2[k]=playerCfg["allianceDonate"][nextCount][1]
        if sid==16 then
            donateRequireTb2[k]=0
        end
        donateRequireTb3[k]=playerCfg["allianceDonate"][nextCount][2]


    end

    return donateRequireTb1,donateRequireTb2,donateRequireTb3
    
end

function allianceVoApi:checkAllianceDonate(sid)
      local require,require2,require3=self:getAllianceDonateRequire(sid)
      local results={}
      local result=true
      local have={}
      if require[1]>playerVoApi:getGold() then
              results[1]=false
              result=false
              
      else
              results[1]=true
      end
      have[1]=playerVoApi:getGold()
      
      if tonumber(require[2])>playerVoApi:getR1() then
              results[2]=false
              result=false
      else
              results[2]=true
      end
      have[2]=playerVoApi:getR1()
      if tonumber(require[3])>playerVoApi:getR2() then
              results[3]=false
              result=false
      else
              results[3]=true
      end
      have[3]=playerVoApi:getR2()
      if tonumber(require[4])>playerVoApi:getR3() then
              results[4]=false
              result=false
      else
              results[4]=true
      end
      have[4]=playerVoApi:getR3()
      if tonumber(require[5])>playerVoApi:getR4() then
              results[5]=false
              result=false
      else
              results[5]=true
      end
      have[5]=playerVoApi:getR4()

      return result,results,have
end

function allianceVoApi:getLvAndExpAndPer()
    local lvCfg=playerCfg["allianceExp"]
    local percent=100;
    local allianceLv=0
    local curExp=0
    local curMaxExp=0
    if self.selfAlliance.level<self.allianceMaxLevel then
        allianceLv=self.selfAlliance.level
        curExp=self.selfAlliance.exp-tonumber(lvCfg[allianceLv])
        curMaxExp=tonumber(lvCfg[allianceLv+1])-tonumber(lvCfg[allianceLv])
        percent = math.floor(curExp*100/curMaxExp)
    else
    	allianceLv=self.selfAlliance.level
        curExp=self.selfAlliance.exp-tonumber(lvCfg[allianceLv-1])
        curMaxExp=curExp
        percent = math.floor(curExp*100/curMaxExp)
    end

    return allianceLv,curExp,curMaxExp,percent
end

function allianceVoApi:setAllianceExp(exp)
	if exp then
		self.selfAlliance.exp=exp
	end
end
function allianceVoApi:setAllianceLevel(level)
	if level then
		self.selfAlliance.level=level
        self.selfAlliance.maxnum=playerCfg.allianceMember[level]
	end
end

function allianceVoApi:getDonateCount(key)
	local donateCount=0
	if key and self.selfAlliance and self.selfAlliance.donateCount and self.selfAlliance.lastDonateTime then
		local lastTime=self.selfAlliance.lastDonateTime
		if lastTime==0 then
			donateCount=0
		else
			if G_isToday(lastTime)==false then
				donateCount=0
			else
				if key==1 then
					key="gold"
				elseif key==2 then
					key="r1"
				elseif key==3 then
					key="r2"
				elseif key==4 then
					key="r3"
				elseif key==5 then
					key="r4"
				end
				if self.selfAlliance.donateCount[key] then
					donateCount=tonumber(self.selfAlliance.donateCount[key]) or 0
				end
			end
		end
	end
    return donateCount
end
function allianceVoApi:setLastDonateTime(time)
    if time and self.selfAlliance then
        self.selfAlliance.lastDonateTime=time
    end
end
function allianceVoApi:setDonateCount(key,value)
    if key and self.selfAlliance and self.selfAlliance.donateCount then
    	if self.selfAlliance.donateCount[key]==nil or type(self.selfAlliance.donateCount[key])~="number" then
    		self.selfAlliance.donateCount[key]=0
    	end
    	for k,v in pairs(self.selfAlliance.donateCount) do
    		if tostring(k)==tostring(key) then
    			local donateCount = tonumber(v)+1
    			if value~=nil then
    				donateCount = tonumber(value)
    			end
    			self.selfAlliance.donateCount[key]=donateCount
    		end
    	end
    end
end
function allianceVoApi:donateRefreshData(time,key,value)
	local lastDonateTime=self.selfAlliance.lastDonateTime
	if G_isToday(lastDonateTime)==false then
		if key and self.selfAlliance and self.selfAlliance.donateCount then
			-- self.selfAlliance.donateCount[key]=0
			if self.selfAlliance.donateCount then
				for k,v in pairs(self.selfAlliance.donateCount) do
		    		self.selfAlliance.donateCount[k]=0
		    	end
		    end
		end
	end
	if time then
		self:setLastDonateTime(time)
	end
	self:setDonateCount(key,value)
end

function allianceVoApi:getDonateMaxNum()
	local maxNum=self.donateMaxNum
    -- 每日捐献次数上限+2
	local vipPrivilegeSwitch=base.vipPrivilegeSwitch
	if vipPrivilegeSwitch and vipPrivilegeSwitch.vdn==1 then
		local vipRelatedCfg=playerCfg.vipRelatedCfg
		if vipRelatedCfg and vipRelatedCfg.donateAddNum and vipRelatedCfg.donateAddNum[1] and vipRelatedCfg.donateAddNum[2] then
			local needVipLevel=vipRelatedCfg.donateAddNum[1]
			local addNum=vipRelatedCfg.donateAddNum[2]
			local vipLevel=playerVoApi:getVipLevel()
			if vipLevel>=needVipLevel then
				maxNum=maxNum+addNum
			end
		end
	end
    return maxNum
end

function allianceVoApi:apointRefreshData(key,data)
    if self.selfAlliance then
    
        if self.selfAlliance.ainfo and self.selfAlliance.ainfo.a and self.selfAlliance.ainfo.a[key] and self.selfAlliance.ainfo.a[key]>=allianceActiveCfg.allianceActive[key] then
                do return end
        end
        if self.selfAlliance.apoint ==nil then
            self.selfAlliance.apoint=0
        end
        if data then
	        -- print(data.apoint,data.alevel,data.apoint_at,data.ainfo)
            if data.apoint then
                self.selfAlliance.apoint=tonumber(data.apoint)
            end
            if data.alevel then
                self.selfAlliance.alevel=tonumber(data.alevel)
            end
            if data.apoint_at then
                self.selfAlliance.apoint_at=tonumber(data.apoint_at)
            end
            if data.ainfo then
                self.selfAlliance.ainfo=data.ainfo
            end
        else

            self.selfAlliance.apoint=self.selfAlliance.apoint+allianceActiveCfg.allianceActivePoint[key]
            if self.selfAlliance.apoint>=allianceActiveCfg.ActiveMaxPoint then
                self.selfAlliance.apoint=allianceActiveCfg.ActiveMaxPoint
            end
            self.selfAlliance.apoint_at=base.serverTime
            
            if self.selfAlliance.ainfo == nil then
                self.selfAlliance.ainfo={}
            end
            if self.selfAlliance.ainfo.a == nil then
                self.selfAlliance.ainfo.a={}
            end
            if self.selfAlliance.ainfo.a[key] ==nil then
                self.selfAlliance.ainfo.a[key]=0
            end
            if self.selfAlliance.ainfo.a[key]< allianceActiveCfg.allianceActive[key] then
                self.selfAlliance.ainfo.a[key]=self.selfAlliance.ainfo.a[key]+1
            end
        end

        if self.selfAlliance.alevel<SizeOfTable(allianceActiveCfg.allianceALevelPoint) and self.selfAlliance.apoint>allianceActiveCfg.allianceALevelPoint[self.selfAlliance.alevel+1] then
            self.selfAlliance.alevel=self.selfAlliance.alevel+1
        end

        local uid=playerVoApi:getUid()
        
        local myApoint = allianceMemberVoApi:getApoint(uid)
        myApoint = myApoint+allianceActiveCfg.allianceActivePoint[key]
        allianceMemberVoApi:setApoint(uid,myApoint,base.serverTime)

        
        local params={}
        params[1]=uid
        params[2]=self.selfAlliance.apoint
        params[3]=self.selfAlliance.alevel
        params[4]=self.selfAlliance.apoint_at
        params[5]=self.selfAlliance.ainfo
        params[6]=myApoint
        
        chatVoApi:sendUpdateMessage(17,params,playerVoApi:getPlayerAid()+1)
    end
end

function allianceVoApi:setMaxLevel(lv)
	self.allianceMaxLevel=tonumber(lv)
end

function allianceVoApi:getMaxLevel()
    return self.allianceMaxLevel
end
function allianceVoApi:getMaxExp()
	local maxLevel=self:getMaxLevel()
	local maxExp=playerCfg.allianceExp[maxLevel+1]
    return maxExp
end

function allianceVoApi:getJoinTime()
	if self.selfAlliance then
		if self.selfAlliance.joinTime then
    		return tonumber(self.selfAlliance.joinTime) or 0
    	else
    		return 0
    	end
    end
    return 0
end
--[[
function allianceVoApi:setJoinTime(joinTime)
	if joinTime then
		if self.selfAlliance then
			self.selfAlliance.joinTime=tonumber(joinTime) or 0
	    else
	    	self.selfAlliance.joinTime=0
	    end
	end
end
]]
function allianceVoApi:isJoinFirstDay()
	do return false end
	local joinTime=self:getJoinTime()
	if G_isToday(joinTime)==true then
		return true
	else
		return false
	end
end
--是否在军团战获胜buff阶段
function allianceVoApi:isAllianceWarBuff()
    local result=false
    local num=0
    if self.selfAlliance~=nil and self.selfAlliance.alliancewar~=nil and self.selfAlliance.alliancewar.own_at~=nil then
        local wartime=tonumber(self.selfAlliance.alliancewar.own_at)
        if base.serverTime>wartime and base.serverTime<wartime+24*3600 then
           result=true
           num=self.selfAlliance.alliancewar.resaddition
        end
    end
    return result,num
end

--是否在军团战开战期间
function allianceVoApi:isInAllianceWar()
    local result=false
    if self.selfAlliance~=nil and self.selfAlliance.alliancewar~=nil and self.selfAlliance.alliancewar.opents~=nil and self.selfAlliance.alliancewar.opents.et~=nil then
        local stTime=tonumber(self.selfAlliance.alliancewar.opents.st)
        local etTime=tonumber(self.selfAlliance.alliancewar.opents.et)
        if base.serverTime>stTime-allianceWarCfg.prepareTime and base.serverTime<etTime then
            result=true
        end
    end
    return result
end
--是否可以捐献
function allianceVoApi:isCanDonate()
    local isCanDonate=false
    if self.selfAlliance.allianceDonateMembers~=nil then
        if SizeOfTable(self.selfAlliance.allianceDonateMembers)>=self.selfAlliance.maxnum+self.selfAlliance.addDonateCount then
            for k,v in pairs(self.selfAlliance.allianceDonateMembers) do
                if playerVoApi:getUid()== tonumber(v) then
                    isCanDonate=true
                    break
                end
            end
        else
            isCanDonate=true
        end
    end
    if self.selfAlliance.allianceDonateMembers==nil then
        isCanDonate=true
    end


    return isCanDonate
end
--是否可以参加军团战
function allianceVoApi:isCanAllianceWar()
    local isCan=true
    if tonumber(self.selfAlliance.joinTime)+60*60*24>base.serverTime then
        isCan=false
    end
    isCan=true
    return isCan
end


function allianceVoApi:isRefreshActiveData()
    if self.selfAlliance.apoint_at and self.selfAlliance.apoint_at>0 and G_isToday(self.selfAlliance.apoint_at)==false then
        --[[self.selfAlliance.ainfo = {}
        self.selfAlliance.ar = {}
        
        self.selfAlliance.ar_at=G_getWeeTs(base.serverTime)
        local function callback(fn,data)
        
        end--]]
        G_getAlliance()
		return true
	end
	return false

end

function allianceVoApi:setLastActiveSt()
    self.lastActiveSt = base.serverTime
end

function allianceVoApi:getActiveRewardRequest()
    local function resourceCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.ainfo then
                local updateData={ainfo=sData.data.ainfo}
                self:formatSelfAllianceData(updateData)
                self:setLastActiveSt()
                local alliance=self:getSelfAlliance()
                if G_isToday(alliance.apoint_at or 0)==false then
                    local updateData={ainfo={}}
                    self:formatSelfAllianceData(updateData)
                end
            end
        end
    end
    local cmd="alliance.getresource"
    local params={}
    local callback=resourceCallback
    return cmd,params,callback
end

function allianceVoApi:getUnReadEventNum()
	return self.unReadEventNum
end

function allianceVoApi:setUnReadEventNum(num)
	self.unReadEventNum=num
end

function allianceVoApi:getCanReward()
	local canReward={}
	local alliance=self:getSelfAlliance()
	local hadRewardTotal=self:getActiveRewardTotal()
	if alliance.alevel and allianceActiveCfg.allianceActiveReward[alliance.alevel]>0 then
		if alliance.ainfo.r then
			for k,v in pairs(alliance.ainfo.r) do
				if k and v then
					local hadRewardR=0
					if hadRewardTotal[k] then
						hadRewardR=hadRewardTotal[k]
					end
					if v>hadRewardR then
						canReward[k]=math.ceil((v-hadRewardR)*allianceActiveCfg.allianceActiveReward[alliance.alevel])
					end
				end
			end
		end
	end
	return canReward
end

function allianceVoApi:getAllActiveRewards()
  	local alliance=allianceVoApi:getSelfAlliance()
	local function rewardCallback(fn,data)
    	local ret,sData=base:checkServerData(data)
      	if ret==true then
        	if sData.data.res and type(sData.data.res) and SizeOfTable(sData.data.res)>0 then
				local ar={}
				local hadRewardTotal=self:getActiveRewardTotal()
				local hadReward=self:getActiveReward()
				local tipStr=getlocal("daily_lotto_tip_10")
				local i=1
				for k,v in pairs(sData.data.res) do
					playerVoApi:setValue(k,playerVo[k]+tonumber(v))
					if hadReward[k] then
						hadReward[k]=hadReward[k]+v
					else
					hadReward[k]=v
				end
				hadRewardTotal[k]=alliance.ainfo.r[k]
				local name=getItem(tostring(k),"u")
				if i==SizeOfTable(sData.data.res) then
					tipStr=tipStr..name.." x"..v
				else
					tipStr=tipStr..name.." x"..v..","
				end
				i=i+1
			end
          	ar.a=hadReward
          	ar.r=hadRewardTotal
          	self:refreshActiveReward(ar,base.serverTime)
          	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
        end    
      end
    end
    if G_isToday(self:getJoinTime())==true then
     	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_activie_joinToday"),28)
    else
      	if alliance.ainfo and alliance.ainfo.r and SizeOfTable(alliance.ainfo.r)>0 then
        	socketHelper:allianceActiveReward(alliance.ainfo.r,rewardCallback)
      	end
    end
end


--军团领地
function allianceVoApi:setDomainList(list)
	self.allianceDomainList = list
end

function allianceVoApi:getNeedGetDomainList()
    local needFlag=false
    if base.serverTime-self.lastGetDomainListTime>(60*10) then
        needFlag=true
    end
    return needFlag
end

function allianceVoApi:setLastDomainListTime(time)
    if time then
        self.lastGetDomainListTime=time
    end
end

function allianceVoApi:getDomainList()
	return self.allianceDomainList
end

function allianceVoApi:getDomainNum()
	return SizeOfTable(self.allianceDomainList)
end

function allianceVoApi:getShowDomainNum()
	local listNum=self:getDomainNum()
	local showNum=listNum
	if listNum>(self.domainPage*self.perPageNum) then
		showNum=(self.domainPage*self.perPageNum)
	end
	return showNum
end

--获取列表中自己军团信息
function allianceVoApi:getSelfAllianceByDomainList()
	local selfAlliance=self:getSelfAlliance()
	if selfAlliance then
		local list=self:getDomainList()
		if list then
			for k,v in pairs(list) do
				if tostring(v[4])==tostring(selfAlliance.aid) then
					do return v end
				end
			end
		end
		return selfAlliance
	end
end

-- 获取军团资金
function allianceVoApi:getAlliancePoint()
	return self.selfAlliance.point
end

-- 改变军团资金（参数为负，则为减少）
function allianceVoApi:changeAlliancePoint(changeNum)
	self.selfAlliance.point = self.selfAlliance.point + changeNum
end

--判断是否在某跨服战期间，返回跨服战类型
function allianceVoApi:checkIfInWar()
	if base.joinOrQuitAllianceInWar == 1 then
	    --群雄争霸\怒海争锋
	    if base.serverWarLocalSwitch == 1 and serverWarLocalVoApi then
	        local status = serverWarLocalVoApi:checkStatus() 
	        if status and status > 0 then
	            return 1
	        end
	    end

	    if base.serverWarTeamSwitch==1 and serverWarTeamVoApi then
	        local status = serverWarTeamVoApi:checkStatus()
	        if status and status > 0 and status < 40 then
	            return 2
	        end
	    end
	end
    return nil
end

--是否需要重新请求推荐列表
function allianceVoApi:IfNeedResetRecommendList()
	if self.recommendList == nil or  self.recommendListLastTs + 300 < base.serverTime then
	   return true
    end
    return false
end

--是否需要重新请求推荐列表
function allianceVoApi:resetRecommendList(callback)
	local function afterGetList(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.list then
            	self:clearRecommendList()
            	self.recommendList = {}
            	self.recommendListLastTs = base.serverTime

                local listData = sData.data.list
                local listNum = 1
                for k,v in pairs(listData) do
                	local avo1 = allianceVo:new()
					local requests
					local fight_limit=0
					local level_limit=0
					local territorylv = 0--军团领地主基地等级
					if v.fight_limit then
						fight_limit=tonumber(v.fight_limit)
					end
					if v.level_limit then
						level_limit=tonumber(v.level_limit)
					end
					if v.territorylv then
						territorylv = tonumber(v.territorylv)
					end
					if listNum<4 then--最多显示3个
					    avo1:initWithData(tonumber(v.aid),v.name,0,0,tonumber(v.num),tonumber(v.maxnum),tonumber(v.rank),tonumber(v.fight),nil,tonumber(v.type),nil,nil,0,nil,requests,0,fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,v.logo)
						avo1:initWithData2(territorylv)
						table.insert(self.recommendList,avo1)
						listNum=listNum+1
					end
                end
                if callback then
                	callback()
                end
            end
        end
	end
	socketHelper:getRecommendAllianceList(afterGetList)
end

function allianceVoApi:getRecommendList()
    return self.recommendList
end

function allianceVoApi:clearRecommendList()
    if self.recommendList then
		for k,v in pairs(self.recommendList) do
			self.recommendList[k]=nil
		end
		self.recommendList=nil
	end
end

function allianceVoApi:getJoinAid()
	return self.joinAid
end

function allianceVoApi:setJoinAid(aid)
	self.joinAid = aid
end

function allianceVoApi:initRecritment(rData)
	self.recruitmentNum = tonumber(rData.n)
	self.recruitmentLastTs = tonumber(rData.t)
	self.recruitmentLastTs2 = self.recruitmentLastTs
end

--当天是否可以往世界聊天发送招贤纳士公告（每天3次）
function allianceVoApi:checkIfCanRecruitment()
	if self.recruitmentNum >= 3 and G_isToday(self.recruitmentLastTs) == true then
	    return 0
	end
	if self.recruitmentLastTs2 and self.recruitmentLastTs2 + 5 > base.serverTime then
		return -1
	end
	return 1
end

function allianceVoApi:setRecritment(callback)
	base:setWait()
	base:setNetWait()
	local function afterGetData(fn,data)
        local ret,sData=base:checkServerData(data)
        base:cancleWait()
		base:cancleNetWait()
        if ret==true then
            if sData and sData.data and sData.data.recruit then
                local aData = sData.data.recruit
            	self.recruitmentNum = tonumber(aData.n)
            	self.recruitmentLastTs = tonumber(aData.t)
            	self.recruitmentLastTs2 = base.serverTime
            	if callback then
            		callback()
            	end
            end
        end
	end
	socketHelper:setAllianceRecritment(afterGetData)	
end


function allianceVoApi:getAllianceFromServerByAid(aid,callback)
	local function afterGetData(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.info then
                local aData = sData.data.info
            	local avo = allianceVo:new()
				local requests
				local fight_limit=0
				local level_limit=0
				local territorylv = 0--军团领地主基地等级
				if aData.fight_limit then
					fight_limit=tonumber(aData.fight_limit)
				end
				if aData.level_limit then
					level_limit=tonumber(aData.level_limit)
				end
				if aData.territorylv then
					territorylv = tonumber(aData.territorylv)
				end
				avo:initWithData(tonumber(aData.aid),aData.name,tonumber(aData.exp),tonumber(aData.level),tonumber(aData.num),tonumber(aData.maxnum),tonumber(aData.rank),tonumber(aData.fight),aData.desc,tonumber(aData.type),aData.commander,aData.notice,tonumber(aData.oid),aData.oname,requests,tonumber(aData.commander_id),fight_limit,level_limit,nil,nil,nil,nil,nil,nil,nil,nil,aData.logo)
				avo:initWithData2(territorylv)
				-- if self.recruitmentList == nil then
				-- 	self.recruitmentList = {}
				-- end
				-- table.insert(self.recruitmentList,avo)
				-- if SizeOfTable(self.recruitmentList) > 20 then--最多保留20个军团数据
				-- 	table.remove(self.recruitmentList,1)
				-- end
                if callback then
                	callback(avo)
                end
            end
        end
	end
	socketHelper:getAllianceDetail(aid,afterGetData)
end

--根据军团ID返回军团信息
function allianceVoApi:getAllianceByAid(aid)
	if aid then
		aid = tonumber(aid)
		if aid and aid > 0 then
			local selfAlliance = allianceVoApi:getSelfAlliance()
			if selfAlliance and tonumber(selfAlliance.aid) == tonumber(aid) then
				return selfAlliance
			end

			-- if self.recruitmentList then
			-- 	for k,v in pairs(self.recruitmentList) do
			-- 		if v and tonumber(v.aid) == tonumber(aid) then
			-- 			return v
			-- 		end
			-- 	end
			-- end

			-- local list = self:getRankOrGoodList()
			-- if list then
			-- 	for k,v in pairs(list) do
			-- 		if v and tonumber(v.aid) == tonumber(aid) then
			-- 			return v
			-- 		end
			-- 	end
			-- end
		end
	end
	return nil
end

function allianceVoApi:showAllianceDialog(layerNum,tabIdx)
	require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
    local td=allianceDialog:new(tabIdx or 1,layerNum)
    G_AllianceDialogTb[1]=td
    local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function allianceVoApi:checkIsHasAlliance(layerNum)
	if allianceVoApi:isHasAlliance()==false then
		if layerNum then
	        local function confirm()
	            allianceVoApi:showAllianceDialog(layerNum)    
	        end
	        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),function()end,getlocal("dialog_title_prompt"),getlocal("ac_unitepower_tab1_lb5"),nil,layerNum,nil,nil,confirm,getlocal("cancel"),getlocal("alliance_email_title3"))
		end
		return false
    end
    return true
end

-- 是否为军团长或者副团长
function allianceVoApi:checkIsAllianceManager()
	if self:isHasAlliance() then
		local selfAlliance=self:getSelfAlliance()
        if selfAlliance and (tonumber(selfAlliance.role)==1 or tonumber(selfAlliance.role)==2) then
			return true
		end
	end
	return false
end

-- 是否为军团长
function allianceVoApi:checkIsAllianceMaster()
	if self:isHasAlliance() then
		local selfAlliance=self:getSelfAlliance()
        if selfAlliance and tonumber(selfAlliance.role)==2 then
			return true
		end
	end
	return false
end

function allianceVoApi:getAllianceLevel()
	local lv = 0
	local vo = self:getSelfAlliance()
	if vo and vo.level then
		lv = vo.level
	end
	return lv
end

--弹出推荐军团相关方法
function allianceVoApi:setRecommonFlag()
	self.recommonflag = true
end
 
 --设置时间
function allianceVoApi:setRecommonTimes()
	local uid = playerVoApi:getUid() --玩家uid
	local key1 = "allianceRecommon".."@"..uid
	local key2 = "allianceRefuse".."@"..uid
	self.lasttime = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(key1))
 
	if self.lasttime == nil or self.lasttime == "" then --上次拒绝时间
		self.lasttime = 0
	end
	local refuseTimes = tonumber(CCUserDefault:sharedUserDefault():getStringForKey(key2))
	if refuseTimes == nil or refuseTimes == "" then --拒绝次数
	    refuseTimes = 0
	end
 
	local betweentimes = 0
	self.recommonTimes = 0 --时间间隔
 
	local timecfg = playerCfg.allianceRecommendTime
	if  refuseTimes > #timecfg then
		refuseTimes = #timecfg
	end

	if refuseTimes == 0 or lastTimes == 0 then
		self.recommonTimes = 0
	end
	if refuseTimes > 0 then 
		self.recommonTimes = timecfg[refuseTimes]
	end
end

function allianceVoApi:showRecommonDialog()
	self.recommonflag = false 
	if self:isHasAlliance()  == false  and self.recommonTimes ~= nil and  self.lasttime ~= nil and base.serverTime - self.lasttime  - self.recommonTimes >= 0  and tonumber(buildingVoApi:getMainBuildLevel()) >= 4 and self.isOpen == false  and G_checkSwitchOpen("allianceRecommonopen") == true then
		local function recomcallback(fn,data)
			local ret,sData = base:checkServerData(data)
			if ret == true and sData.data.allianceInfo  and SizeOfTable(sData.data.allianceInfo) ~= 0 then
				if base.allShowedCommonDialog <= 0 or base.allShowedSmallDialog <= 0 then
					require "luascript/script/componet/recommendAllianceSmallDialog"
					local td = recommendAllianceSmallDialog:new()
					td:updateSdata(sData.data)
					if td:checkIsOpen() == true then
						td:init(2)
						self.isOpen = true
						self:setRecommonFlag()
					end
				else
					self:setRecommonFlag()
				end
			else
				local uid = playerVoApi:getUid()
                local key1 = "allianceRecommon".."@"..uid
	            local key2 = "allianceRefuse".."@"..uid
                CCUserDefault:sharedUserDefault():setStringForKey(key1, base.serverTime)
	            local refuseTimes = CCUserDefault:sharedUserDefault():getStringForKey(key2)
                if refuseTimes == "" or refuseTimes == nil then
                    CCUserDefault:sharedUserDefault():setStringForKey(key2, 1)
                else
                    CCUserDefault:sharedUserDefault():setStringForKey(key2, refuseTimes + 1)
                end
				self:setRecommonTimes()
				self:setRecommonFlag()
			end
		end
		socketHelper:alliance_recommend(recomcallback)
	else
		self:setRecommonFlag() 
	end
end

function allianceVoApi:setIsOpen()
	if self.isOpen ~= nil then 
		self.isOpen = false
	end
end

function allianceVoApi:getActiveLevel()
	if self.selfAlliance and self.selfAlliance.alevel then
		return self.selfAlliance.alevel
	end
	return 1
end