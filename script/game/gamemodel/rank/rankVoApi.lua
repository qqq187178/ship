rankVoApi={
	fightingRank={},
	starRank={},
	creditRank={},
}

function rankVoApi:clear()
    self:clearFightingRank()
    self:clearStarRank()
    self:clearCreditRank()
end
function rankVoApi:clearFightingRank()
    if self.fightingRank~=nil then
        for k,v in pairs(self.fightingRank) do
            self.fightingRank[k]=nil
        end
        self.fightingRank=nil
    end
    self.fightingRank={}
end
function rankVoApi:clearStarRank()
    if self.starRank~=nil then
        for k,v in pairs(self.starRank) do
            self.starRank[k]=nil
        end
        self.starRank=nil
    end
    self.starRank={}
end
function rankVoApi:clearCreditRank()
    if self.creditRank~=nil then
        for k,v in pairs(self.creditRank) do
            self.creditRank[k]=nil
        end
        self.creditRank=nil
    end
    self.creditRank={}
end

function rankVoApi:formatRank(type,data)
	local key=nil
	if type==1 then
		key="fightingRank"
	elseif type==2 then
		key="starRank"
	end
	if key~=nil then
		require "luascript/script/game/gamemodel/rank/rankVo"
        self[key].isMore=false

        if self[key].selfRank==nil or SizeOfTable(self[key].selfRank)==0 then
			local value
		    if type==1 then
				value=playerVoApi:getPlayerPower()
			elseif type==2 then
				value=checkPointVoApi:getStarNum()
			end
			local fc = playerVoApi:getPlayerPower()
			local pic = playerVoApi:getPic()
			local rank = playerVoApi:getRank()

		    local rvo = rankVo:new()
		    rvo:initWithData(playerVoApi:getUid(),playerVoApi:getPlayerName(),playerVoApi:getPlayerLevel(),"100+",value,fc,pic,rank)
			self[key].selfRank=rvo
		end

        
		if data.myranking~=nil then
			self[key].selfRank=nil
			local selfRank=data.myranking
		    local rvo = rankVo:new()
		    local cRank=selfRank[4] or 0
		    if cRank<=0 then
		    	cRank="100+"
		    end
		    local fc,pic,rank,aName
		    if type==1 then
		    	fc = selfRank[5]
		    	if selfRank[6] ~= nil then
			    	pic = selfRank[6]
			    end
			    if selfRank[7] ~= nil then
			    	rank = selfRank[7]
			    end
			    if selfRank[8] ~= nil then
			    	aName = selfRank[8]
			    end
		    else
		    	if selfRank[6] ~= nil then
			    	fc = selfRank[6]
			    end
			    if selfRank[7] ~= nil then
			    	pic = selfRank[7]
			    end
			    if selfRank[8] ~= nil then
			    	rank = selfRank[8]
			    end
			    if selfRank[9] ~= nil then
			    	aName = selfRank[9]
			    end
			end
		    rvo:initWithData(selfRank[1],selfRank[2],selfRank[3],cRank,selfRank[5],fc,pic,rank,aName)
			self[key].selfRank=rvo
		end
		if data.ranking~=nil then
			local rankData=data.ranking
			if self[key].rankData==nil then
				self[key].rankData={}
			end
			local num=0
			local fc,pic,rank,aName
			for k,v in pairs(rankData) do
		        local vo = rankVo:new()
		        fc = nil
		        pic = nil
                rank = nil
			    if type==1 then
			    	fc = v[5]
			    	if v[6] ~= nil then
				    	pic = v[6]
				    end
				    if v[7] ~= nil then
				    	rank = v[7]
				    end
				    if v[8] ~= nil then
				    	aName = v[8]
				    end
			    else
			    	if v[6] ~= nil then
				    	fc = v[6]
				    end
				    if v[7] ~= nil then
				    	pic = v[7]
				    end
				    if v[8] ~= nil then
				    	rank = v[8]
				    end
				    if v[9] ~= nil then
				    	aName = v[9]
				    end
			    end
		        vo:initWithData(v[1],v[2],v[3],v[4],v[5],fc,pic,rank,aName)
		        table.insert(self[key].rankData,vo)
				num=num+1
			end
			local function sortAsc(a, b)
				return a.cRank < b.cRank
			end
			table.sort(self[key].rankData,sortAsc)
			
			if self[key].page==nil then
				self[key].page=1
			else
				self[key].page=self[key].page+1
			end
			if self[key].page<5 and num>=20 then
				self[key].isMore=true
			end
		end
        
        require "luascript/script/game/gamemodel/friends/friendMailVoApi"
		local flag=friendMailVoApi:getFlag()
		if flag==-1 then
			local function callbackList(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
				end
			end
			socketHelper:friendsList(callbackList)
		end
	end
end


function rankVoApi:formatCreditRank(data,myData)
	local key="creditRank"
	require "luascript/script/game/gamemodel/rank/rankVo"
    self[key].isMore=false

	if myData~=nil then
		self[key].selfRank=nil
		local selfRank=myData
	    local rvo = rankVo:new()
	    -- local cRank=selfRank[5] or 0
	    -- if cRank<=0 then
	    -- 	cRank="100+"
	    -- end
	    local fc,pic,rank,aName
	    if selfRank[6] ~= nil then
	    	fc = selfRank[6]
	    end
	    if selfRank[7] ~= nil then
	    	pic = selfRank[7]
	    end
	    if selfRank[8] ~= nil then
	    	rank = selfRank[8]
	    end
	    if selfRank[9] ~= nil then
	    	aName = selfRank[9]
	    end
	    rvo:initWithData(selfRank[4],selfRank[1],selfRank[2],selfRank[5],selfRank[3],fc,pic,rank,aName)
		self[key].selfRank=rvo
	elseif self[key].selfRank==nil or SizeOfTable(self[key].selfRank)==0 then
		
	    local value=playerVoApi:getRankPoint()-playerVoApi:getTodayRankPoint()--playerVoApi:getCredit()
	    if value < 0 then
	    	value = 0
	    end
	    local rvo = rankVo:new()
	    rvo:initWithData(playerVoApi:getUid(),playerVoApi:getPlayerName(),playerVoApi:getPlayerLevel(),"100+",value,playerVoApi:getPlayerPower(),playerVoApi:getPic(),playerVoApi:getRank())
		self[key].selfRank=rvo

	end


    self[key].page=1
    if data ~= nil then
    	local index=1
    	if self[key].rankData==nil then
			self[key].rankData={}
		end
		-- local num=0
		local fc,pic,rank
		for k,v in pairs(data) do
	        local vo = rankVo:new()
	        fc = nil
	        pic = nil
	        rank = nil
	        if v[6] ~= nil then
		    	fc = v[6]
		    end
		    if v[7] ~= nil then
		    	pic = v[7]
		    end
		    if v[8] ~= nil then
		    	rank = v[8]
		    end
	        vo:initWithData(v[4],v[1],v[2],v[5],tonumber(v[3]),fc,pic,rank)
	        table.insert(self[key].rankData,vo)
			index=index+1
			-- num = num + 1
		end

		-- if self[key].page==nil then
		-- 	self[key].page=1
		-- else
		-- 	self[key].page=self[key].page+1
		-- end
		-- if self[key].page<5 and num>=20 then
		-- 	self[key].isMore=true
		-- end
    end

    require "luascript/script/game/gamemodel/friends/friendMailVoApi"
	local flag=friendMailVoApi:getFlag()
	if flag==-1 then
		local function callbackList(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then

			end
		end
		socketHelper:friendsList(callbackList)
	end
end

function rankVoApi:getFightingRank()
	if self.fightingRank==nil then
		self.fightingRank={}
	end
	return self.fightingRank
end
function rankVoApi:getStarRank()
	if self.starRank==nil then
		self.starRank={}
	end
	return self.starRank
end
function rankVoApi:getCreditRank()
	if self.creditRank==nil then
		self.creditRank={}
	end
	return self.creditRank
end

function rankVoApi:getRank(type)
	if type==0 then
		return self:getFightingRank()
	elseif type==1 then
		return self:getStarRank()
	elseif type==2 then
		return self:getCreditRank()
	end
	return {}
end

function rankVoApi:getRankNum(type)
	local rData=self:getRank(type).rankData
	local num=0
	if rData~=nil then
		num=SizeOfTable(rData)+1
	end
	return num
end

function rankVoApi:hasMore(type)
	local rData=self:getRank(type)
	local isMore=rData.isMore
	if isMore then
		return true
	end
	return false
end