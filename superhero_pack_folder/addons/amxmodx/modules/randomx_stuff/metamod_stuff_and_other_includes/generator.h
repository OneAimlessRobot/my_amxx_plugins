/*
(c) Copyright 2005, Rukia
  */

#include "MersenneTwister.h"

// prevent double include
#ifndef __GEN_H__
#define __GEN_H__

#define min(a,b) ((a < b) ? a : b)
#define max(a,b) ((a > b) ? a : b)
#define clamp(v,m,M) ((m < M)?( ( v <= m) ? m : ( ( v >= M )? M : v) ) : ( ( v <= M) ? M : ( ( v >= m )? m : v) ) )

class Generator
{
protected:
	MTRand Machine;

public:
	bool RandomBool( const long& iten );  
	long RandomInt( const long& lower, const long& upper, const long& iten );  
	float RandomFloat( const float& lower, const float& upper, const long& iten );  
	char* RandomString( const long& length );
	char* RandomAlpha( const long& length );
	int* RandomArray( const long& length );
	char* RandomSalt( const long& length );
};

inline bool Generator::RandomBool( const long& iten )
{
	if(iten < 1) return Machine.randBool();

	bool val = Machine.randBool();
	for(long i = 0; i < iten; i++) val = Machine.randBool();

	return val;
}

inline long Generator::RandomInt( const long& lower, const long& upper, const long& iten )
{
	long val = Machine.randInt(lower,upper);
	if( (iten < 1) || (iten == 1) ) return val;
	bool low_up = Machine.randBool();

	for(long i = 0; i < iten; i++)
	{
		val = (low_up)?
				Machine.randInt(val,upper)
						:
				Machine.randInt(lower,val);

		low_up = Machine.randBool();
	}

	return val;
}

inline float Generator::RandomFloat( const float& lower, const float& upper, const long& iten )
{
	double val = Machine.randDblExc(lower,upper);
	if( (iten < 1) || (iten == 1) ) return float(val);

	bool low_up = Machine.randBool();

	for(long i = 0; i < iten; i++)
	{
		val = (low_up)?
				Machine.randDblExc(val,upper)
						:
				Machine.randDblExc(lower,val);

		low_up = Machine.randBool();
	}

	return float(val);
}

inline char* Generator::RandomString( const long& length )
{
	char* str = new char[length];

	for(long i = 0; i < length - 1; i++) str[i] = static_cast<char>(Machine.randInt(1,255));

	str[length - 1] = 0;

	return str;
}

inline char* Generator::RandomAlpha( const long& length )
{
	char* str = new char[length];

	for(long i = 0; i < length - 1; i++) str[i] = static_cast<char>(Machine.randInt(32,126));

	str[length - 1] = 0;

	return str;
}

inline int* Generator::RandomArray( const long& length )
{
	int* array = new int[length];

	for(long i = 0; i < length-1; i++) array[i] = Machine.randInt();

	array[length-1] = 0;

	return array;
}

inline char* Generator::RandomSalt( const long& length)
{
	char* str = new char[length];

	MTRand DeuxExMachina ( Machine.randInt() );

	long holder = 0;
	while(1) 
	{
		if(DeuxExMachina.randInt(0, 100) == 50) 
		{
			str[holder] = static_cast<char>(DeuxExMachina.randInt(32,126));
			holder += 1;
			if(holder == length-1) break;
		}
	}

	str[length-1] = 0;

	return str;
}


#endif
